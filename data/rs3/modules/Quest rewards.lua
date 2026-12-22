local p = {}

local onmain = require('Module:Mainonly').on_main
local getArgs = require("Module:Arguments").getArgs
local yesno = require('Module:Yesno')
local lang = mw.language.getContentLanguage()
local currentTitle = mw.title.getCurrentTitle()
local bucket = mw.ext.bucket

local function onQuickGuide()
    return currentTitle.subpageText == "Quick guide"
end

function p.main(frame)
    local args = getArgs(frame)

    local name = args.name
    local image = args.image or 'yes'
    local image2 = args.image2
    local imagedesc = args.imagedesc
    local image2desc = args.image2desc
    local miniquest = args.miniquest
    local rewards = args.rewards
    local qp = tonumber(args.qp)
    local qp_details = args['qp details']
    local early_bird_bonus = args['early bird bonus']
    local post_quest = args['post quest']
    local music = args['music']

    local ret = mw.html.create('div')

    if miniquest then
        qp = qp or 0
    else
        qp = qp or 1
    end

    if yesno(image) then
        if image2 then
            ret:wikitext(mw.getCurrentFrame():preprocess('{{Switch infobox' ..
                '|text1  = ' .. imagedesc ..
                '|item1 = [[File:' .. name .. ' reward.png|center]]' ..
                '|text2 = ' .. image2desc ..
                '|item2 = [[File:' .. image2 .. '.png|center]]' ..
                '}}'))
        else
            ret:wikitext('[[File:' .. name .. ' reward.png|center]]')
        end
    end

    if qp and qp > 0 then
        ret:wikitext('\n'):wikitext('* ' .. qp .. ' [[Quest points|' .. lang:plural(qp, 'quest point', 'quest points') .. ']]')
        if qp_details then
            ret:wikitext(qp_details)
        end
    end

    if rewards then
        ret:wikitext('\n'):wikitext(rewards)
    end

    if early_bird_bonus then
        ret:wikitext('\n'):wikitext(';Early bird bonus'):wikitext('\n'):wikitext(early_bird_bonus)
    end

    if post_quest then
        ret:wikitext('\n'):wikitext(';Additional rewards/activities'):wikitext('\n'):wikitext(post_quest)
    end

    if music then
        ret:wikitext('\n'):wikitext(';Music unlocked'):wikitext('\n'):wikitext(music)
    end

    if onmain() and not onQuickGuide() then
        bucket("quest_rewards").sub(name).put({
            quest_points = qp,
            rewards = rewards,
            post_rewards = post_quest,
            music = music,
        })
    end

    return tostring(ret)
end

return p