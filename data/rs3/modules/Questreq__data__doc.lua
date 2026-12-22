{{Documentation|isData=1}}
==How to update this page==
First off, why is this now a module? This is now a module because with Lua we can perform the task at hand many times more efficiently. So what's different?
* Each quest is only listed ''once'', unlike before where if a quest was a requirement for another quest, you would also have to add its required quests. It made the page huge and filled with redundancy.
* Everything was done at once. This is mostly because of the above point. Now, we use recursion to list subrequirements.
* Only 1 parameter, links are tidied automatically

=== Getting started ===
So how do you update this template? First off, it's not a template. The [[Template:Questreq]] is just going to be a wrapper template so that everything is neater. The actual code for creating the list is hosted at [[Module:Questreq]]. '''You do not edit this page to add new quests'''. To add a new quest, you need to find [[Module:Questreq/data]].

Why is the quest list on a different page? It's cleaner. If the main module has a problem that needs editing, it'll be more helpful to have significant changes split off from quest additions.

So how do you add a new quest? This is really easy actually, though someone without coding experience might find it confusing. I'll try to dumb it down as much as possible and take it step by step.

# Find [[Module:Questreq/data]] and open the editor
# Find where to place a quest in alphabetical order (remember that articles—the, a, an—are not included for ordering, so "The Giant Dwarf" begins with "Giant" and not "The")

=== Syntax ===
# Add a new line and start it with a tab character <span style="white-space:pre; background:blue;">	</span> (you can copy that blue colored character there or copy it in the editor when you're adding)
# After the tab character, add the quest name '''surrounded with quote marks (")''' and '''surround that with square brackets'''. So if the quest was called "Desert Treasure", we would add <code>["Desert Treasure"]</code> after the tab character.
# After that quest name, add this: <code> = {},</code>
# At this point, our whole line is:
#: <span style="white-space:pre; background:blue;">	</span><code>["Desert Treasure"] = {},</code>
#: It is important that '''every quest follow this format'''
# If there are no required quests or miniquests for the quest you just added, then it is finished, and you can press save, but if there are, continue following these steps:
# For every quest that is required for what you are adding, edit the list (the stuff surrounded by <code>{}</code>) with the quest names
# '''Every quest name needs to be surrounded by quote marks (")''' and '''all of this strings need to be followed by a comma (,) except for the last one'''
#* Let's say the quests required are "The Dig Site" and "Priest in Peril"
## Every quest when added to the list needs to follow '''the exact same casing'''. If there are any differences, then the list will not work properly. You can check the line the quest required is on to see what casing to use.
## So we want to edit <code>{}</code> to include those quests. Following the instructions above, we would come out with <code>{"The Dig Site", "Priest in Peril"}</code>
##* Final product is: <span style="white-space:pre; background:blue;">	</span><code>["Desert Treasure"] = {"The Dig Site", "Priest in Peril"},</code>
#* It is '''extremely important to remember''' that you cannot use a quote mark in the quest name without escaping it, because the quote is the delimiter of the string. Escaping means you add a backslash (\) before the quote. So if another quest was called "Desert's "Greatest" Treasure", it would be included in the list as <code>"Desert's \"Greatest\" Treasure"</code>.

For examples, see the code below. You could also simply copy an existing line and then modify the contents of the quotes as required.

If you're afraid of screwing up or forget what's important, here's what absolutely needs to be remembered for names:
* Surrounded by quotes
* Exact casing
* Strict consistency in name
* Commas to separate

===Sub-requirements===
So what do I about quests required for the quests required for the quest I just added? Nothing, you do nothing. If you entered the name correctly into the list, then it will automatically make the sublists and the subsublists. In other words, '''only add quests that are direct requirements to the quest being added'''.

===Special requirements===
What if a quest doesn't need to be completely finished, but it needs to have been started to progress with another? That's all thought of. If a quest doesn't need completion, then begin the string with <code>Partial:</code>, with that exact casing and no spaces. So if we didn't need to complete Desert Treasure, then that part of the list would be <code>"Partial:Desert Treasure"</code>.

What if a quest only needs 1 or two quests to start, but requires a ton more for additional rewards? Then create 2 separate entries. The first one should be the normal quest name and the bare minimum requirements. So for example <code>["Fate of the Gods"]</code> followed by the required quests. The second entry should be the same quest name, but prefixed with <code>Full:</code>, so <code>["Full:Fate of the Gods"]</code>.

What if a quest is listed on the "Follows events of:" on the quest guide, which means the quest is required to complete for full comprehension or lore requirement, you can add <code>Follows:</code> as a prefix of a quest name on a new line along with the original requirement. So for example <code>["Follows:Missing, Presumed Death"]</code> followed by the required quests on the next line of <code>["Missing, Presumed Death"]</code>.

What if what is required is not an actual quest or something else that makes it not appear in the list? Then you can still add it. If you needed 50 quest points from any means to start a quest, you can add <code><nowiki>"Misc:50 [[quest points]]"</nowiki></code>. If something is not found in the list, then the module will not attempt to look for a sublist. It will list it as a requirement, and be done with that point.

Do we need to have "(quest)" for some pages? Yes, you should use the exact page name of the quest and be consistent. If the quest name is ambiguous with another thing (e.g. [[Shilo Village]]/[[Shilo Village (location)]]) and there is legitimate reason for another page to be more important than the quest page, then the disambiguated name should be used. Consider beginning a discussion on [[F:YG|the forums]] to determine the most important topic of that name.

===Troubleshooting===
What is a script error? A script error means something went wrong. If you understand Lua, you can take a chance yourself, or you can post a message to [[Module talk:Questreq]] or [[RS:A]]/[[RS:UH]].

By default, you will be prevented from saving a change to these pages if your edit has a syntax error. You may need to start from scratch and follow the instructions more obediently. If you think you did as described perfectly and still can't save, then post a message to [[Module talk:Questreq]] or [[RS:A]]/[[RS:UH]].

If something isn't displaying correctly, that's not good. Post a message to [[Module talk:Questreq]] or [[RS:A]]/[[RS:UH]].