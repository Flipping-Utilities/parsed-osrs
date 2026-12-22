{{documentation}}

Builds augmented degrade boilerplate from <code>p.main</code> and charge drain tooltips from <code>p.main_tooltip</code>.

Exposes <code>p.get_base</code>, which returns an item's base charge drain rate given its tier and slot, and also exposes <code>p.get_tooltip</code>, which is called by <code>p.main_tooltip</code>.

This module does not currently add tooltip information to augmented items, nor does it add coin drain amounts.