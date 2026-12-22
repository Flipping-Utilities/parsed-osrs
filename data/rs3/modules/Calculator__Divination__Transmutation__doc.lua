{{Documentation}}

This module collects information about items that can be made via transmutation and generates the table shown on [[Calculator:Divination/Transmutation]].

This module gathers data from Bucket in two ways: first by querying for all shops in The Arch to obtain chimes prices for items they sell, and second by querying for all items in the [[:Category:Items creatable by transmutation|Items creatable by transmutation]] category.

==Troubleshooting missing items==
If an item recipe is missing from this calculator, check to ensure that item's article has a {{T|Infobox Recipe}} on it with a <code>method</code> that contains (case-insensitive) the word "transmutation" (which adds the category referenced above to the article).