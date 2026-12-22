{{Documentation}}

Used to parse the common infobox date wikicode format of <code><nowiki>[[27 February]] [[2002]]</nowiki></code>, split it into its components, and then populate a target date [[metawg:Extension:Bucket|Bucket]]. For examples, see [[Bucket:release_date]] or [[Bucket:removal_date]].

Can be used directly (such as in modules) or via a template (such as {{T|BucketReleaseDate}} or {{T|BucketRemovalDate}}). The former should pass the target Bucket name as the third parameter, while the latter should add an invoke arg of <code>bucket_name</code>, e.g. <code><nowiki>{{#invoke:BucketDate|main|bucket_name=prom_date}}</nowiki></code>.