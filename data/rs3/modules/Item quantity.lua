--[=[
Creates item-and-quantity output for use inside other Lua modules or the
Scribunto debug console. The module supports two inline formats and two
single-cell table formats. It does not expose a frame-facing main function.

Entries
=======
Entries are supplied as sequential numbered pairs:
* item1, item2, ...
    Item page or link text. A plain page name, [[Page]], or
    [[Page|display text]] may be used.
* quantity1, quantity2, ...
    Quantity displayed with the corresponding item.

item1 and quantity1 are required. Numbered entries cannot be skipped, and
both values must be supplied for every index.

Shared and indexed arguments
============================
Except where noted otherwise, an argument may be shared by every entry or
may be overridden for a specific entry by appending its index. For example,
size applies to every entry, while size2 overrides it for item2. An indexed
value always takes precedence over the shared value.

Arguments used by all four public functions
===========================================
* link / link#
    Link target. Defaults to the target parsed from item#. In the two table
    functions, the value "no" removes the image link and, for _plinkt_amount,
    also makes the text unlinked.
* pic / pic#
    Image filename without the File: prefix or extension. Defaults to link.
* size / size#
    Image size in pixels. Supply only the number, without "px".
* separator / separator#
    Text between the amount and item. Defaults to &times;. Use "none" to omit
    the separator while retaining its anchor position in table output.
* formatNumber / formatNumber#
    Yes/no value controlling comma formatting. Defaults to yes.
* amountAfter / amountAfter#
    Yes/no value controlling whether the item appears before the separator
    and amount. Defaults to no.

Arguments used by _plink_amount
===============================
* txt / txt#
    Linked display text. Defaults to the display text parsed from item#.

Arguments used by both table functions
======================================
* gif / gif#
    A truthy value changes the image extension from .png to .gif. Omit it or
    pass false to use .png.
* beforeAmount / beforeAmount#
    Inline text before the amount in the amount cell.
* afterAmount / afterAmount#
    Inline text after the amount in the opposite amount-side cell.
* beforeAmountColumn / beforeAmountColumn#
    Text in its own column immediately before the amount group.
* afterAmountColumn / afterAmountColumn#
    Text in its own column immediately after the amount group.
* beforeLink / beforeLink#
    Inline text before the image for _plinkpt_amount, or before the linked
    text for _plinkt_amount.
* afterLink / afterLink#
    Inline text after the image for _plinkpt_amount, or after the linked text
    for _plinkt_amount.
* beforeLinkColumn / beforeLinkColumn#
    Text in its own column before the image area for _plinkpt_amount, or
    before the linked-text cell for _plinkt_amount.
* afterLinkColumn / afterLinkColumn#
    Text in its own column after the image area for _plinkpt_amount, or after
    the linked-text cell for _plinkt_amount.
* amountAlign / amountAlign#
    Fallback text alignment for both amount-side cells.
* amountLeftAlign / amountLeftAlign#
    Text alignment for the amount-side cell left of the separator. Overrides
    amountAlign for that cell. Defaults to right.
* amountRightAlign / amountRightAlign#
    Text alignment for the amount-side cell right of the separator. Overrides
    amountAlign for that cell.
* beforeAmountColumnAlign / beforeAmountColumnAlign#
    Text alignment for beforeAmountColumn.
* afterAmountColumnAlign / afterAmountColumnAlign#
    Text alignment for afterAmountColumn.
* imageAlign / imageAlign#
    Text alignment for the image cell. _plinkt_amount defaults to centre.
    _plinkpt_amount aligns towards the separator unless a separate text
    column lies between the separator and image, in which case it defaults
    to centre.
* beforeLinkColumnAlign / beforeLinkColumnAlign#
    Text alignment for beforeLinkColumn.
* afterLinkColumnAlign / afterLinkColumnAlign#
    Text alignment for afterLinkColumn.

The alignment values are passed directly to CSS text-align.

Arguments used only by _plinkt_amount
=====================================
* txt / txt#
    Linked display text. Defaults to the display text parsed from item#.
* nowrap / nowrap#
    Use "yes" to prevent the linked-text cell from wrapping.
* width / width#
    Linked-text cell width in pixels. With nowrap=yes, this is treated as a
    minimum width so the cell can expand without overflowing.
* text-style / text-style#
    Value emitted as the linked-text cell's CSS text-style property.
* linkAlign / linkAlign#
    Text alignment for the linked-text cell.

Shared-only table arguments
===========================
These arguments are not indexed:
* separatorAlign
    Text alignment for the shared separator anchor column.
* fluidColumns
    Yes/no value. When enabled, only the separator is aligned across entries;
    columns on either side size independently to each entry's content.
* nopic
    _plinkt_amount only. Yes/no value that removes the image column.

Public functions
================
* _plink_amount
    Inline quantity, image, and linked text.
* _plinkp_amount
    Inline quantity and image only.
* _plinkpt_amount
    Grid output for one existing table cell, with quantity and image only.
* _plinkt_amount
    Grid output for one existing table cell, with quantity, image, and linked
    text.
]=]

local p = {}

require('Module:Mw.html extension')

local commas  = require('Module:Addcommas')._add
local getArgs = require('Module:Arguments').getArgs
local yn      = require('Module:Yesno')

--[=[ get_max_index
-- Finds the highest numbered item or quantity argument
-- Inputs:
--      args           User argument table
--      item_arg       Base item argument name
--      quantity_arg   Base quantity argument name
-- Returns:
--      Highest numeric suffix found, or 0 when none exists
--]=]
local function get_max_index(args, item_arg, quantity_arg)
    local max_index = 0

    for key in pairs(args) do
        if type(key) == 'string' then
            local item_index = tonumber(key:match('^' .. item_arg .. '(%d+)$'))
            local quantity_index = tonumber(key:match('^' .. quantity_arg .. '(%d+)$'))

            if item_index and item_index > max_index then
                max_index = item_index
            end

            if quantity_index and quantity_index > max_index then
                max_index = quantity_index
            end
        end
    end

    return max_index
end

--[=[ get_entries
-- Validates sequential item/quantity pairs and builds the entry list
-- Inputs:
--      args           User argument table
--      item_arg       Base item argument name
--      quantity_arg   Base quantity argument name
-- Returns:
--      Entries containing index, item, and quantity
--]=]
local function get_entries(args, item_arg, quantity_arg)
    local entries = {}
    local max_index = get_max_index(args, item_arg, quantity_arg)

    if max_index == 0 then
        error(string.format('The %s1= and %s1= parameters are required', item_arg, quantity_arg), 0)
    end

    for index = 1, max_index do
        local item = args[item_arg .. index]
        local quantity = args[quantity_arg .. index]

        if item == nil and quantity == nil then
            error(string.format('The %s%d= and %s%d= parameters cannot be skipped', item_arg, index, quantity_arg, index), 0)
        end

        if item == nil then
            error(string.format('The %s%d= parameter is required', item_arg, index), 0)
        end

        if quantity == nil then
            error(string.format('The %s%d= parameter is required', quantity_arg, index), 0)
        end

        entries[#entries + 1] = {
            index = index,
            item = item,
            quantity = quantity
        }
    end

    return entries
end

--[=[ get_argument
-- Gets an indexed argument, falling back to its shared value
-- Inputs:
--      args    User argument table
--      name    Base argument name
--      index   Entry index
-- Returns:
--      Argument value
--      Whether an indexed or shared value was supplied
--]=]
local function get_argument(args, name, index)
    local indexed_value = args[name .. index]

    if indexed_value ~= nil then
        return indexed_value, true
    end

    if args[name] ~= nil then
        return args[name], true
    end

    return nil, false
end

--[=[ get_item_parts
-- Parses a plain item name, unpiped link, or piped link
-- Inputs:
--      item   Item input
-- Returns:
--      Link target
--      Display text
--]=]
local function get_item_parts(item)
    local link, txt = item:match('^%[%[([^|%]]+)|([^%]]+)%]%]$')

    if link then
        return link, txt
    end

    link = item:match('^%[%[([^%]]+)%]%]$')

    if link then
        return link, link
    end

    return item, item
end

--[=[ get_entry_options
-- Resolves all supported shared and indexed options for one entry
-- Inputs:
--      args     User argument table
--      entry    Entry containing index, item, and quantity
--      plinkt   Whether table-only options should be resolved
-- Returns:
--      Normalised options for the entry
--]=]
local function get_entry_options(args, entry, plinkt)
    local item_link, item_txt = get_item_parts(entry.item)
    local link, has_link = get_argument(args, 'link', entry.index)
    local pic, has_pic = get_argument(args, 'pic', entry.index)
    local txt, has_txt = get_argument(args, 'txt', entry.index)
    local size = get_argument(args, 'size', entry.index)
    local separator = get_argument(args, 'separator', entry.index)
    local format_number = get_argument(args, 'formatNumber', entry.index)
    local amount_after = get_argument(args, 'amountAfter', entry.index)
    local gif = plinkt and get_argument(args, 'gif', entry.index) or nil
    local nowrap = plinkt and get_argument(args, 'nowrap', entry.index) or nil
    local width = plinkt and get_argument(args, 'width', entry.index) or nil
    local text_style = plinkt and get_argument(args, 'text-style', entry.index) or nil
    local before_amount = plinkt and get_argument(args, 'beforeAmount', entry.index) or nil
    local before_amount_column = plinkt and get_argument(args, 'beforeAmountColumn', entry.index) or nil
    local after_amount = plinkt and get_argument(args, 'afterAmount', entry.index) or nil
    local after_amount_column = plinkt and get_argument(args, 'afterAmountColumn', entry.index) or nil
    local before_link = plinkt and get_argument(args, 'beforeLink', entry.index) or nil
    local before_link_column = plinkt and get_argument(args, 'beforeLinkColumn', entry.index) or nil
    local after_link = plinkt and get_argument(args, 'afterLink', entry.index) or nil
    local after_link_column = plinkt and get_argument(args, 'afterLinkColumn', entry.index) or nil
    local amount_align = plinkt and get_argument(args, 'amountAlign', entry.index) or nil
    local before_amount_column_align = plinkt and get_argument(args, 'beforeAmountColumnAlign', entry.index) or nil
    local amount_left_align = plinkt and get_argument(args, 'amountLeftAlign', entry.index) or amount_align
    local separator_align = plinkt and args.separatorAlign or nil
    local amount_right_align = plinkt and get_argument(args, 'amountRightAlign', entry.index) or amount_align
    local after_amount_column_align = plinkt and get_argument(args, 'afterAmountColumnAlign', entry.index) or nil
    local image_align = plinkt and get_argument(args, 'imageAlign', entry.index) or nil
    local before_link_column_align = plinkt and get_argument(args, 'beforeLinkColumnAlign', entry.index) or nil
    local link_align = plinkt and get_argument(args, 'linkAlign', entry.index) or nil
    local after_link_column_align = plinkt and get_argument(args, 'afterLinkColumnAlign', entry.index) or nil

    if not has_link then
        link = item_link
    end

    if not has_pic then
        pic = link
    end

    if not has_txt then
        txt = item_txt
    end

    return {
        link = tostring(link or ''),
        pic = tostring(pic or ''),
        txt = tostring(txt or ''),
        size = size,
        separator = separator,
        format_number = yn(format_number, true),
        amount_after = yn(amount_after, false),
        gif = gif,
        nowrap = nowrap,
        width = width,
        text_style = text_style,
        before_amount = before_amount,
        before_amount_column = before_amount_column,
        after_amount = after_amount,
        after_amount_column = after_amount_column,
        before_link = before_link,
        before_link_column = before_link_column,
        after_link = after_link,
        after_link_column = after_link_column,
        before_amount_column_align = before_amount_column_align,
        amount_left_align = amount_left_align,
        separator_align = separator_align,
        amount_right_align = amount_right_align,
        after_amount_column_align = after_amount_column_align,
        image_align = image_align,
        before_link_column_align = before_link_column_align,
        link_align = link_align,
        after_link_column_align = after_link_column_align
    }
end

--[=[ format_image
-- Builds image wikitext from the resolved entry options
-- Inputs:
--      options   Resolved entry options
--      plinkt    Whether table image behaviour should be used
-- Returns:
--      Image wikitext
--]=]
local function format_image(options, plinkt)
    local filetype = plinkt and options.gif and 'gif' or 'png'
    local link = options.link
    local image_link = plinkt and link:lower() == 'no' and '' or link
    local size = options.size and ('|' .. options.size .. 'px') or ''

    return string.format(
        '[[File:%s.%s|link=%s%s|alt=RuneScape inventory image of %s]]',
        options.pic,
        filetype,
        image_link,
        size,
        options.pic
    )
end

--[=[ format_link
-- Builds linked or unlinked item text
-- Inputs:
--      options   Resolved entry options
--      plinkt    Whether link=no should produce unlinked text
-- Returns:
--      Link or plain text
--]=]
local function format_link(options, plinkt)
    if plinkt and options.link:lower() == 'no' then
        return options.txt
    end

    return string.format('[[%s|%s]]', options.link, options.txt)
end

--[=[ format_amount
-- Formats a quantity with or without comma grouping
-- Inputs:
--      quantity        Quantity value
--      format_number   Whether comma formatting is enabled
-- Returns:
--      Formatted amount
--]=]
local function format_amount(quantity, format_number)
    return format_number and commas(quantity) or tostring(quantity)
end

--[=[ format_separator
-- Resolves the separator, including its default and none special value
-- Inputs:
--      separator   Separator input
-- Returns:
--      Separator text, or nil when omitted
--]=]
local function format_separator(separator)
    if separator == 'none' then
        return nil
    end

    return separator or '&times;'
end

--[=[ format_quantity
-- Builds the inline amount-and-separator text
-- Inputs:
--      quantity        Quantity value
--      separator       Separator input
--      format_number   Whether comma formatting is enabled
--      amount_after    Whether the separator precedes the amount
-- Returns:
--      Formatted quantity and separator
--]=]
local function format_quantity(quantity, separator, format_number, amount_after)
    local amount = format_amount(quantity, format_number)
    separator = format_separator(separator)

    if separator == nil then
        return amount
    end

    if amount_after then
        return string.format('%s&nbsp;%s', separator, amount)
    end

    return string.format('%s&nbsp;%s', amount, separator)
end

--[=[ join_inline
-- Joins non-nil inline values with non-breaking spaces
-- Inputs:
--      ...   Values to join
-- Returns:
--      Joined text
--]=]
local function join_inline(...)
    local output = {}

    for index = 1, select('#', ...) do
        local value = select(index, ...)

        if value ~= nil then
            output[#output + 1] = tostring(value)
        end
    end

    return table.concat(output, '&nbsp;')
end

--[=[ display_inline_output
-- Builds inline quantity, image, and linked-text output
-- Inputs:
--      entries   Validated entries
--      args      User argument table
-- Returns:
--      Inline wikitext
--]=]
local function display_inline_output(entries, args)
    local output = {}

    for _, entry in ipairs(entries) do
        local options = get_entry_options(args, entry, false)
        local item = string.format(
            '%s&nbsp;%s',
            format_image(options, false),
            format_link(options, false)
        )
        local quantity = format_quantity(
            entry.quantity,
            options.separator,
            options.format_number,
            options.amount_after
        )

        output[#output + 1] = options.amount_after
            and string.format('%s&nbsp;%s', item, quantity)
            or string.format('%s&nbsp;%s', quantity, item)
    end

    return table.concat(output, '&nbsp;')
end

--[=[ display_inline_picture_output
-- Builds inline quantity-and-image output
-- Inputs:
--      entries   Validated entries
--      args      User argument table
-- Returns:
--      Inline wikitext
--]=]
local function display_inline_picture_output(entries, args)
    local output = {}

    for _, entry in ipairs(entries) do
        local options = get_entry_options(args, entry, false)
        local image = format_image(options, false)
        local quantity = format_quantity(
            entry.quantity,
            options.separator,
            options.format_number,
            options.amount_after
        )

        output[#output + 1] = options.amount_after
            and string.format('%s&nbsp;%s', image, quantity)
            or string.format('%s&nbsp;%s', quantity, image)
    end

    return table.concat(output, '&nbsp;')
end

--[=[ get_display_entries
-- Pairs each validated entry with its resolved table-display options
-- Inputs:
--      entries   Validated entries
--      args      User argument table
-- Returns:
--      Display entries
--]=]
local function get_display_entries(entries, args)
    local display_entries = {}

    for _, entry in ipairs(entries) do
        display_entries[#display_entries + 1] = {
            entry = entry,
            options = get_entry_options(args, entry, true)
        }
    end

    return display_entries
end

--[=[ get_column_flags
-- Determines which optional columns and amount orders occur in table output
-- Inputs:
--      display_entries   Entries with resolved display options
-- Returns:
--      Boolean column and order flags
--]=]
local function get_column_flags(display_entries)
    local flags = {
        before_amount = false,
        after_amount = false,
        before_link = false,
        after_link = false,
        amount_before = false,
        amount_after = false
    }

    for _, display_entry in ipairs(display_entries) do
        local options = display_entry.options

        flags.before_amount = flags.before_amount or options.before_amount_column ~= nil
        flags.after_amount = flags.after_amount or options.after_amount_column ~= nil
        flags.before_link = flags.before_link or options.before_link_column ~= nil
        flags.after_link = flags.after_link or options.after_link_column ~= nil
        flags.amount_before = flags.amount_before or not options.amount_after
        flags.amount_after = flags.amount_after or options.amount_after
    end

    return flags
end

--[=[ add_grid_cell
-- Adds one styled span to a grid or nested fluid group
-- Inputs:
--      root        mw.html parent node
--      value       Cell contents
--      cell_type   Cell type used for default styling
--      options     Resolved entry options
--      alignment   Explicit text alignment
-- Returns:
--      nothing
--]=]
local function add_grid_cell(root, value, cell_type, options, alignment)
    local default_alignment
    local has_value = value ~= nil and tostring(value) ~= ''
    local nowrap = cell_type == 'link'
        and options.nowrap
        and tostring(options.nowrap):lower() == 'yes'

    if cell_type == 'amount-left' then
        default_alignment = 'right'
    elseif cell_type == 'image' then
        default_alignment = 'center'
    end

    root:tag('span')
        :cssIf(cell_type == 'amount-left', 'white-space', 'pre')
        :cssIf(cell_type == 'amount-right', 'white-space', 'pre')
        :cssIf(has_value, 'margin-right', '0.25em')
        :cssIf(alignment or default_alignment, 'text-align', alignment or default_alignment)
        :cssIf((cell_type == 'link' or cell_type == 'image') and not nowrap, 'white-space', 'normal')
        :cssIf((cell_type == 'link' or cell_type == 'image') and not nowrap, 'overflow-wrap', 'normal')
        :cssIf((cell_type == 'link' or cell_type == 'image') and not nowrap, 'word-break', 'normal')
        :cssIf(nowrap, 'white-space', 'nowrap')
        :cssIf(
            cell_type == 'link' and options.width,
            nowrap and 'min-width' or 'width',
            tostring(options.width or '') .. 'px'
        )
        :cssIf(
            cell_type == 'link' and options.text_style,
            'text-style',
            options.text_style
        )
        :wikitext(value)
        :done()
end

--[=[ get_amount_cells
-- Splits an entry's amount content around the separator anchor
-- Inputs:
--      entry     Entry containing the quantity
--      options   Resolved entry options
-- Returns:
--      Left amount-side content
--      Separator content
--      Right amount-side content
--]=]
local function get_amount_cells(entry, options)
    local amount = format_amount(entry.quantity, options.format_number)
    local separator = format_separator(options.separator)

    if options.amount_after then
        return options.before_amount, separator, join_inline(amount, options.after_amount)
    end

    return join_inline(options.before_amount, amount), separator, options.after_amount
end

--[=[ get_picture_grid_columns
-- Builds the aligned-grid column definition for _plinkpt_amount
-- Inputs:
--      flags   Column and amount-order flags
-- Returns:
--      CSS grid-template-columns value
--]=]
local function get_picture_grid_columns(flags)
    local columns = {}
    local mixed_order = flags.amount_before and flags.amount_after
    local link_column = mixed_order and 'max-content' or 'minmax(min-content, 1fr)'

    if flags.amount_after then
        if flags.before_link then
            columns[#columns + 1] = 'max-content'
        end

        columns[#columns + 1] = link_column

        if flags.after_link then
            columns[#columns + 1] = 'max-content'
        end
    end

    if flags.before_amount then
        columns[#columns + 1] = 'max-content'
    end

    columns[#columns + 1] = 'max-content'
    columns[#columns + 1] = 'max-content'
    columns[#columns + 1] = 'max-content'

    if flags.after_amount then
        columns[#columns + 1] = 'max-content'
    end

    if flags.amount_before then
        if flags.before_link then
            columns[#columns + 1] = 'max-content'
        end

        columns[#columns + 1] = link_column

        if flags.after_link then
            columns[#columns + 1] = 'max-content'
        end
    end

    return table.concat(columns, ' ')
end

--[=[ get_picture_default_alignment
-- Gets the aligned _plinkpt_amount image default for one amount order
-- Inputs:
--      flags          Column and amount-order flags
--      amount_after   Whether the image is left of the separator
-- Returns:
--      CSS text-align value
--]=]
local function get_picture_default_alignment(flags, amount_after)
    if amount_after then
        if flags.after_link or flags.before_amount then
            return 'center'
        end

        return 'right'
    end

    if flags.after_amount or flags.before_link then
        return 'center'
    end

    return 'left'
end

--[=[ get_fluid_picture_default_alignment
-- Gets the fluid _plinkpt_amount image default for one entry
-- Inputs:
--      options   Resolved entry options
-- Returns:
--      CSS text-align value
--]=]
local function get_fluid_picture_default_alignment(options)
    if options.amount_after then
        if options.after_link_column or options.before_amount_column then
            return 'center'
        end

        return 'right'
    end

    if options.after_amount_column or options.before_link_column then
        return 'center'
    end

    return 'left'
end

--[=[ create_fluid_group
-- Creates one independently sized side of a fluid row
-- Inputs:
--      root        Outer mw.html grid
--      alignment   Outer-grid alignment, normally start or end
-- Returns:
--      Nested mw.html span
--]=]
local function create_fluid_group(root, alignment)
    return root:tag('span')
        :css('display', 'inline-grid')
        :css('grid-auto-flow', 'column')
        :css('grid-auto-columns', 'max-content')
        :css('align-items', 'center')
        :css('justify-self', alignment)
end

--[=[ add_fluid_cell
-- Adds a non-empty cell to a fluid row group
-- Inputs:
--      root        Nested fluid-group node
--      value       Cell contents
--      cell_type   Cell type used for styling
--      options     Resolved entry options
--      alignment   Explicit text alignment
-- Returns:
--      nothing
--]=]
local function add_fluid_cell(root, value, cell_type, options, alignment)
    if value ~= nil and tostring(value) ~= '' then
        add_grid_cell(root, value, cell_type, options, alignment)
    end
end

--[=[ display_picture_fluid_output
-- Builds fluid _plinkpt_amount output with the separator as the shared anchor
-- Inputs:
--      entries   Validated entries
--      args      User argument table
-- Returns:
--      HTML output
--]=]
local function display_picture_fluid_output(entries, args)
    local display_entries = get_display_entries(entries, args)
    local root = mw.html.create('div')
        :css('display', 'grid')
        :css('grid-template-columns', 'max-content max-content max-content')
        :css('column-gap', '0')
        :css('align-items', 'center')

    for _, display_entry in ipairs(display_entries) do
        local entry = display_entry.entry
        local options = display_entry.options
        local amount_left, separator, amount_right = get_amount_cells(entry, options)
        local image = table.concat({
            options.before_link or '',
            format_image(options, true),
            options.after_link or ''
        })
        local image_alignment = options.image_align
            or get_fluid_picture_default_alignment(options)
        local left = create_fluid_group(root, 'end')

        if options.amount_after then
            add_fluid_cell(
                left,
                options.before_link_column,
                'other',
                options,
                options.before_link_column_align
            )
            add_fluid_cell(
                left,
                image,
                'image',
                options,
                image_alignment
            )
            add_fluid_cell(
                left,
                options.after_link_column,
                'other',
                options,
                options.after_link_column_align
            )
            add_fluid_cell(
                left,
                options.before_amount_column,
                'other',
                options,
                options.before_amount_column_align
            )
        else
            add_fluid_cell(
                left,
                options.before_amount_column,
                'other',
                options,
                options.before_amount_column_align
            )
        end

        add_fluid_cell(
            left,
            amount_left,
            'amount-left',
            options,
            options.amount_left_align
        )
        left:done()

        add_grid_cell(
            root,
            separator,
            'separator',
            options,
            options.separator_align
        )

        local right = create_fluid_group(root, 'start')

        add_fluid_cell(
            right,
            amount_right,
            'amount-right',
            options,
            options.amount_right_align
        )
        add_fluid_cell(
            right,
            options.after_amount_column,
            'other',
            options,
            options.after_amount_column_align
        )

        if not options.amount_after then
            add_fluid_cell(
                right,
                options.before_link_column,
                'other',
                options,
                options.before_link_column_align
            )
            add_fluid_cell(
                right,
                image,
                'image',
                options,
                image_alignment
            )
            add_fluid_cell(
                right,
                options.after_link_column,
                'other',
                options,
                options.after_link_column_align
            )
        end

        right:done()
    end

    return tostring(root:allDone())
end

--[=[ display_picture_cell_output
-- Builds fully aligned _plinkpt_amount output
-- Inputs:
--      entries   Validated entries
--      args      User argument table
-- Returns:
--      HTML output
--]=]
local function display_picture_cell_output(entries, args)
    local display_entries = get_display_entries(entries, args)
    local flags = get_column_flags(display_entries)
    local root = mw.html.create('div')
        :css('display', 'grid')
        :css('grid-template-columns', get_picture_grid_columns(flags))
        :css('column-gap', '0')
        :css('align-items', 'center')

    for _, display_entry in ipairs(display_entries) do
        local entry = display_entry.entry
        local options = display_entry.options
        local amount_left, separator, amount_right = get_amount_cells(entry, options)
        local image = table.concat({
            options.before_link or '',
            format_image(options, true),
            options.after_link or ''
        })
        local show_link_left = options.amount_after
        local show_link_right = not options.amount_after

        if flags.amount_after then
            if flags.before_link then
                add_grid_cell(
                    root,
                    show_link_left and options.before_link_column or nil,
                    'other',
                    options,
                    options.before_link_column_align
                )
            end

            add_grid_cell(
                root,
                show_link_left and image or nil,
                'image',
                options,
                options.image_align or get_picture_default_alignment(flags, true)
            )

            if flags.after_link then
                add_grid_cell(
                    root,
                    show_link_left and options.after_link_column or nil,
                    'other',
                    options,
                    options.after_link_column_align
                )
            end
        end

        if flags.before_amount then
            add_grid_cell(
                root,
                options.before_amount_column,
                'other',
                options,
                options.before_amount_column_align
            )
        end

        add_grid_cell(
            root,
            amount_left,
            'amount-left',
            options,
            options.amount_left_align
        )
        add_grid_cell(
            root,
            separator,
            'separator',
            options,
            options.separator_align
        )
        add_grid_cell(
            root,
            amount_right,
            'amount-right',
            options,
            options.amount_right_align
        )

        if flags.after_amount then
            add_grid_cell(
                root,
                options.after_amount_column,
                'other',
                options,
                options.after_amount_column_align
            )
        end

        if flags.amount_before then
            if flags.before_link then
                add_grid_cell(
                    root,
                    show_link_right and options.before_link_column or nil,
                    'other',
                    options,
                    options.before_link_column_align
                )
            end

            add_grid_cell(
                root,
                show_link_right and image or nil,
                'image',
                options,
                options.image_align or get_picture_default_alignment(flags, false)
            )

            if flags.after_link then
                add_grid_cell(
                    root,
                    show_link_right and options.after_link_column or nil,
                    'other',
                    options,
                    options.after_link_column_align
                )
            end
        end
    end

    return tostring(root:allDone())
end

--[=[ get_cell_grid_columns
-- Builds the aligned-grid column definition for _plinkt_amount
-- Inputs:
--      flags   Column and amount-order flags
--      nopic   Whether the image column is omitted
-- Returns:
--      CSS grid-template-columns value
--]=]
local function get_cell_grid_columns(flags, nopic)
    local columns = {}
    local mixed_order = flags.amount_before and flags.amount_after
    local link_column = mixed_order and 'max-content' or 'minmax(min-content, 1fr)'

    local function add_link_columns()
        if not nopic then
            columns[#columns + 1] = 'max-content'
        end

        if flags.before_link then
            columns[#columns + 1] = 'max-content'
        end

        columns[#columns + 1] = link_column

        if flags.after_link then
            columns[#columns + 1] = 'max-content'
        end
    end

    if flags.amount_after then
        add_link_columns()
    end

    if flags.before_amount then
        columns[#columns + 1] = 'max-content'
    end

    columns[#columns + 1] = 'max-content'
    columns[#columns + 1] = 'max-content'
    columns[#columns + 1] = 'max-content'

    if flags.after_amount then
        columns[#columns + 1] = 'max-content'
    end

    if flags.amount_before then
        add_link_columns()
    end

    return table.concat(columns, ' ')
end

--[=[ display_cell_fluid_output
-- Builds fluid _plinkt_amount output with the separator as the shared anchor
-- Inputs:
--      entries   Validated entries
--      args      User argument table
--      nopic     Whether the image column is omitted
-- Returns:
--      HTML output
--]=]
local function display_cell_fluid_output(entries, args, nopic)
    local display_entries = get_display_entries(entries, args)
    local root = mw.html.create('div')
        :css('display', 'grid')
        :css('grid-template-columns', 'max-content max-content max-content')
        :css('column-gap', '0')
        :css('align-items', 'center')

    for _, display_entry in ipairs(display_entries) do
        local entry = display_entry.entry
        local options = display_entry.options
        local amount_left, separator, amount_right = get_amount_cells(entry, options)
        local image = format_image(options, true)
        local link = table.concat({
            options.before_link or '',
            format_link(options, true),
            options.after_link or ''
        })
        local left = create_fluid_group(root, 'end')

        if options.amount_after then
            if not nopic then
                add_fluid_cell(
                    left,
                    image,
                    'image',
                    options,
                    options.image_align or 'center'
                )
            end

            add_fluid_cell(
                left,
                options.before_link_column,
                'other',
                options,
                options.before_link_column_align
            )
            add_fluid_cell(
                left,
                link,
                'link',
                options,
                options.link_align
            )
            add_fluid_cell(
                left,
                options.after_link_column,
                'other',
                options,
                options.after_link_column_align
            )
            add_fluid_cell(
                left,
                options.before_amount_column,
                'other',
                options,
                options.before_amount_column_align
            )
        else
            add_fluid_cell(
                left,
                options.before_amount_column,
                'other',
                options,
                options.before_amount_column_align
            )
        end

        add_fluid_cell(
            left,
            amount_left,
            'amount-left',
            options,
            options.amount_left_align
        )
        left:done()

        add_grid_cell(
            root,
            separator,
            'separator',
            options,
            options.separator_align
        )

        local right = create_fluid_group(root, 'start')

        add_fluid_cell(
            right,
            amount_right,
            'amount-right',
            options,
            options.amount_right_align
        )
        add_fluid_cell(
            right,
            options.after_amount_column,
            'other',
            options,
            options.after_amount_column_align
        )

        if not options.amount_after then
            if not nopic then
                add_fluid_cell(
                    right,
                    image,
                    'image',
                    options,
                    options.image_align or 'center'
                )
            end

            add_fluid_cell(
                right,
                options.before_link_column,
                'other',
                options,
                options.before_link_column_align
            )
            add_fluid_cell(
                right,
                link,
                'link',
                options,
                options.link_align
            )
            add_fluid_cell(
                right,
                options.after_link_column,
                'other',
                options,
                options.after_link_column_align
            )
        end

        right:done()
    end

    return tostring(root:allDone())
end

--[=[ display_cell_output
-- Builds fully aligned _plinkt_amount output
-- Inputs:
--      entries   Validated entries
--      args      User argument table
--      nopic     Whether the image column is omitted
-- Returns:
--      HTML output
--]=]
local function display_cell_output(entries, args, nopic)
    local display_entries = get_display_entries(entries, args)
    local flags = get_column_flags(display_entries)
    local root = mw.html.create('div')
        :css('display', 'grid')
        :css('grid-template-columns', get_cell_grid_columns(flags, nopic))
        :css('column-gap', '0')
        :css('align-items', 'center')

    for _, display_entry in ipairs(display_entries) do
        local entry = display_entry.entry
        local options = display_entry.options
        local amount_left, separator, amount_right = get_amount_cells(entry, options)
        local image = format_image(options, true)
        local link = table.concat({
            options.before_link or '',
            format_link(options, true),
            options.after_link or ''
        })
        local show_link_left = options.amount_after
        local show_link_right = not options.amount_after

        if flags.amount_after then
            if not nopic then
                add_grid_cell(
                    root,
                    show_link_left and image or nil,
                    'image',
                    options,
                    options.image_align or 'center'
                )
            end

            if flags.before_link then
                add_grid_cell(
                    root,
                    show_link_left and options.before_link_column or nil,
                    'other',
                    options,
                    options.before_link_column_align
                )
            end

            add_grid_cell(
                root,
                show_link_left and link or nil,
                'link',
                options,
                options.link_align
            )

            if flags.after_link then
                add_grid_cell(
                    root,
                    show_link_left and options.after_link_column or nil,
                    'other',
                    options,
                    options.after_link_column_align
                )
            end
        end

        if flags.before_amount then
            add_grid_cell(
                root,
                options.before_amount_column,
                'other',
                options,
                options.before_amount_column_align
            )
        end

        add_grid_cell(
            root,
            amount_left,
            'amount-left',
            options,
            options.amount_left_align
        )
        add_grid_cell(
            root,
            separator,
            'separator',
            options,
            options.separator_align
        )
        add_grid_cell(
            root,
            amount_right,
            'amount-right',
            options,
            options.amount_right_align
        )

        if flags.after_amount then
            add_grid_cell(
                root,
                options.after_amount_column,
                'other',
                options,
                options.after_amount_column_align
            )
        end

        if flags.amount_before then
            if not nopic then
                add_grid_cell(
                    root,
                    show_link_right and image or nil,
                    'image',
                    options,
                    options.image_align or 'center'
                )
            end

            if flags.before_link then
                add_grid_cell(
                    root,
                    show_link_right and options.before_link_column or nil,
                    'other',
                    options,
                    options.before_link_column_align
                )
            end

            add_grid_cell(
                root,
                show_link_right and link or nil,
                'link',
                options,
                options.link_align
            )

            if flags.after_link then
                add_grid_cell(
                    root,
                    show_link_right and options.after_link_column or nil,
                    'other',
                    options,
                    options.after_link_column_align
                )
            end
        end
    end

    return tostring(root:allDone())
end

--[=[ prepare_args
-- Normalises a frame or plain argument table without trimming values
-- Inputs:
--      args   Frame, frame-like table, or plain argument table
-- Returns:
--      Prepared arguments
--]=]
local function prepare_args(args)
    return getArgs(args, {
        trim = false
    })
end

--[=[ _plink_amount
-- Returns inline quantity, image, and linked-text output
-- Inputs:
--      args                           frame, frame-like table, or plain argument table
--      item#                          sequential item page name, unpiped link, or piped link
--      quantity#                      quantity paired with item#
--      link / link#                   shared or indexed link target override
--      pic / pic#                     shared or indexed image filename override
--      txt / txt#                     shared or indexed linked display-text override
--      size / size#                   shared or indexed image size in pixels
--      separator / separator#         shared or indexed amount separator
--      formatNumber / formatNumber#   shared or indexed yes/no control for comma formatting
--      amountAfter / amountAfter#     shared or indexed yes/no control for placing the amount after the item
-- Returns:
--      inline quantity, image, and linked-text wikitext
--]=]
function p._plink_amount(args)
    args = prepare_args(args)

    return display_inline_output(get_entries(args, 'item', 'quantity'), args)
end

--[=[ _plinkp_amount
-- Returns inline quantity-and-image output without a text link
-- Inputs:
--      args                           frame, frame-like table, or plain argument table
--      item#                          sequential item page name, unpiped link, or piped link
--      quantity#                      quantity paired with item#
--      link / link#                   shared or indexed image link target override
--      pic / pic#                     shared or indexed image filename override
--      size / size#                   shared or indexed image size in pixels
--      separator / separator#         shared or indexed amount separator
--      formatNumber / formatNumber#   shared or indexed yes/no control for comma formatting
--      amountAfter / amountAfter#     shared or indexed yes/no control for placing the amount after the image
-- Returns:
--      inline quantity-and-image wikitext
--]=]
function p._plinkp_amount(args)
    args = prepare_args(args)

    return display_inline_picture_output(get_entries(args, 'item', 'quantity'), args)
end

--[=[ _plinkpt_amount
-- Returns quantity-and-image grid output for insertion into one existing table cell
-- Inputs:
--      args                                                 frame, frame-like table, or plain argument table
--      item#                                                sequential item page name, unpiped link, or piped link
--      quantity#                                            quantity paired with item#
--      link / link#                                         shared or indexed image link target override; "no" removes the image link
--      pic / pic#                                           shared or indexed image filename override
--      size / size#                                         shared or indexed image size in pixels
--      separator / separator#                               shared or indexed amount separator; "none" leaves the separator anchor empty
--      formatNumber / formatNumber#                         shared or indexed yes/no control for comma formatting
--      amountAfter / amountAfter#                           shared or indexed yes/no control for placing the amount after the image
--      gif / gif#                                           shared or indexed truthy value for a .gif image
--      beforeAmount / beforeAmount#                         shared or indexed inline text before the amount
--      afterAmount / afterAmount#                           shared or indexed inline text after the amount
--      beforeAmountColumn / beforeAmountColumn#             shared or indexed text in a separate column before the amount group
--      afterAmountColumn / afterAmountColumn#               shared or indexed text in a separate column after the amount group
--      beforeLink / beforeLink#                             shared or indexed inline text before the image
--      afterLink / afterLink#                               shared or indexed inline text after the image
--      beforeLinkColumn / beforeLinkColumn#                 shared or indexed text in a separate column before the image
--      afterLinkColumn / afterLinkColumn#                   shared or indexed text in a separate column after the image
--      amountAlign / amountAlign#                           shared or indexed fallback alignment for both amount-side cells
--      amountLeftAlign / amountLeftAlign#                   shared or indexed alignment for the amount-side cell left of the separator
--      amountRightAlign / amountRightAlign#                 shared or indexed alignment for the amount-side cell right of the separator
--      beforeAmountColumnAlign / beforeAmountColumnAlign#   shared or indexed alignment for beforeAmountColumn
--      afterAmountColumnAlign / afterAmountColumnAlign#     shared or indexed alignment for afterAmountColumn
--      imageAlign / imageAlign#                             shared or indexed image-cell alignment override
--      beforeLinkColumnAlign / beforeLinkColumnAlign#       shared or indexed alignment for beforeLinkColumn
--      afterLinkColumnAlign / afterLinkColumnAlign#         shared or indexed alignment for afterLinkColumn
--      separatorAlign                                       shared alignment for the separator anchor
--      fluidColumns                                         shared yes/no control for independently sized row columns while keeping the separator anchored
-- Returns:
--      HTML grid output for insertion into one table cell
--]=]
function p._plinkpt_amount(args)
    args = prepare_args(args)

    local entries = get_entries(args, 'item', 'quantity')

    if yn(args.fluidColumns, false) then
        return display_picture_fluid_output(entries, args)
    end

    return display_picture_cell_output(entries, args)
end

--[=[ _plinkt_amount
-- Returns quantity, image, and linked-text grid output for insertion into one existing table cell
-- Inputs:
--      args                                                 frame, frame-like table, or plain argument table
--      item#                                                sequential item page name, unpiped link, or piped link
--      quantity#                                            quantity paired with item#
--      link / link#                                         shared or indexed link target override; "no" unlinks both the image and text
--      pic / pic#                                           shared or indexed image filename override
--      txt / txt#                                           shared or indexed linked display-text override
--      size / size#                                         shared or indexed image size in pixels
--      separator / separator#                               shared or indexed amount separator; "none" leaves the separator anchor empty
--      formatNumber / formatNumber#                         shared or indexed yes/no control for comma formatting
--      amountAfter / amountAfter#                           shared or indexed yes/no control for placing the amount after the item
--      gif / gif#                                           shared or indexed truthy value for a .gif image
--      beforeAmount / beforeAmount#                         shared or indexed inline text before the amount
--      afterAmount / afterAmount#                           shared or indexed inline text after the amount
--      beforeAmountColumn / beforeAmountColumn#             shared or indexed text in a separate column before the amount group
--      afterAmountColumn / afterAmountColumn#               shared or indexed text in a separate column after the amount group
--      beforeLink / beforeLink#                             shared or indexed inline text before the linked text
--      afterLink / afterLink#                               shared or indexed inline text after the linked text
--      beforeLinkColumn / beforeLinkColumn#                 shared or indexed text in a separate column before the linked text
--      afterLinkColumn / afterLinkColumn#                   shared or indexed text in a separate column after the linked text
--      amountAlign / amountAlign#                           shared or indexed fallback alignment for both amount-side cells
--      amountLeftAlign / amountLeftAlign#                   shared or indexed alignment for the amount-side cell left of the separator
--      amountRightAlign / amountRightAlign#                 shared or indexed alignment for the amount-side cell right of the separator
--      beforeAmountColumnAlign / beforeAmountColumnAlign#   shared or indexed alignment for beforeAmountColumn
--      afterAmountColumnAlign / afterAmountColumnAlign#     shared or indexed alignment for afterAmountColumn
--      imageAlign / imageAlign#                             shared or indexed image-cell alignment; defaults to centre
--      beforeLinkColumnAlign / beforeLinkColumnAlign#       shared or indexed alignment for beforeLinkColumn
--      linkAlign / linkAlign#                               shared or indexed alignment for the linked-text cell
--      afterLinkColumnAlign / afterLinkColumnAlign#         shared or indexed alignment for afterLinkColumn
--      nowrap / nowrap#                                     shared or indexed yes/no control preventing linked-text wrapping
--      width / width#                                       shared or indexed linked-text width in pixels; with nowrap=yes it becomes a minimum width
--      text-style / text-style#                             shared or indexed CSS text-style value for the linked-text cell
--      separatorAlign                                       shared alignment for the separator anchor
--      fluidColumns                                         shared yes/no control for independently sized row columns while keeping the separator anchored
--      nopic                                                shared yes/no control removing the image column
-- Returns:
--      HTML grid output for insertion into one table cell
--]=]
function p._plinkt_amount(args)
    args = prepare_args(args)

    local entries = get_entries(args, 'item', 'quantity')
    local nopic = yn(args.nopic, false)

    if yn(args.fluidColumns, false) then
        return display_cell_fluid_output(entries, args, nopic)
    end

    return display_cell_output(entries, args, nopic)
end

return p