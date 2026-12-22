{{documentation}}
{{Helper module
|name = TimeAgo
|fname1 = _ago
|ftype1 = table
|fuse1 = Receives a frame with the following arguments:
* @param args[1]            <code>string</code> time string
* @param args.magnitude     <code>string</code> (optional) override the output time's units
* @param args.min_magnitude <code>string</code> (optional) require a minimum unit for the output time
* @param args.ago           <code>string</code>(optional) Replace 'ago' with a different string. Only used for times in the past
* @param args.purge         <code>string</code> (optional) add a purge link to the end of the resulting string. Will not work when testing from debug console
}}