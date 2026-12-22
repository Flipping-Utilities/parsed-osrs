-- <nowiki>
local p = {}
local helper = require('Module:Chart data')
local colors = require('Module:Chart data/Colors')
local rgba = require('Module:Rgba')
local qualitative = helper.colorPalettes.qualitative

local date_labels = {'15 Oct 17','22 Oct 17','29 Oct 17','5 Nov 17','12 Nov 17','19 Nov 17','26 Nov 17','3 Dec 17','10 Dec 17','17 Dec 17','24 Dec 17','31 Dec 17','7 Jan 18','14 Jan 18','21 Jan 18','28 Jan 18','4 Feb 18','11 Feb 18','18 Feb 18','25 Feb 18','4 Mar 18','11 Mar 18','18 Mar 18','25 Mar 18','1 Apr 18','8 Apr 18','15 Apr 18','22 Apr 18','29 Apr 18','6 May 18','13 May 18','20 May 18','10 Jun 18','17 Jun 18','24 Jun 18','1 Jul 18','8 Jul 18','15 Jul 18','22 Jul 18','5 Aug 18','12 Aug 18','29 Jul 18','19 Aug 18','26 Aug 18','2 Sep 18','9 Sep 18','16 Sep 18','23 Sep 18','30 Sep 18','7 Oct 18','14 Oct 18','21 Oct 18','28 Oct 18','4 Nov 18','11 Nov 18','18 Nov 18','2 Dec 18','9 Dec 18','20 Jan 19','27 Jan 19','3 Feb 19','17 Feb 19','24 Feb 19','3 Mar 19','28 Apr 19','5 May 19'}
local date_labels_iso = {'2017-10-15T00:00:00Z','2017-10-22T00:00:00Z','2017-10-29T00:00:00Z','2017-11-05T00:00:00Z','2017-11-12T00:00:00Z','2017-11-19T00:00:00Z','2017-11-26T00:00:00Z','2017-12-03T00:00:00Z','2017-12-10T00:00:00Z','2017-12-17T00:00:00Z','2017-12-24T00:00:00Z','2017-12-31T00:00:00Z','2018-01-07T00:00:00Z','2018-01-14T00:00:00Z','2018-01-21T00:00:00Z','2018-01-28T00:00:00Z','2018-02-04T00:00:00Z','2018-02-11T00:00:00Z','2018-02-18T00:00:00Z','2018-02-25T00:00:00Z','2018-03-04T00:00:00Z','2018-03-11T00:00:00Z','2018-03-18T00:00:00Z','2018-03-25T00:00:00Z','2018-04-01T00:00:00Z','2018-04-08T00:00:00Z','2018-04-15T00:00:00Z','2018-04-22T00:00:00Z','2018-04-29T00:00:00Z','2018-05-06T00:00:00Z','2018-05-13T00:00:00Z','2018-05-20T00:00:00Z','2018-06-10T00:00:00Z','2018-06-17T00:00:00Z','2018-06-24T00:00:00Z','2018-07-01T00:00:00Z','2018-07-08T00:00:00Z','2018-07-15T00:00:00Z','2018-07-22T00:00:00Z','2018-08-05T00:00:00Z','2018-08-12T00:00:00Z','2018-07-29T00:00:00Z','2018-08-19T00:00:00Z','2018-08-26T00:00:00Z','2018-09-02T00:00:00Z','2018-09-09T00:00:00Z','2018-09-16T00:00:00Z','2018-09-23T00:00:00Z','2018-09-30T00:00:00Z','2018-10-07T00:00:00Z','2018-10-14T00:00:00Z','2018-10-21T00:00:00Z','2018-10-28T00:00:00Z','2018-11-04T00:00:00Z','2018-11-11T00:00:00Z','2018-11-18T00:00:00Z','2018-12-02T00:00:00Z','2018-12-09T00:00:00Z','2019-01-20T00:00:00Z','2019-01-27T00:00:00Z','2019-02-03T00:00:00Z','2019-02-17T00:00:00Z','2019-02-24T00:00:00Z','2019-03-03T00:00:00Z','2019-04-28T00:00:00Z','2019-05-05T00:00:00Z'}
local null = nil

function p.template(datasets)
	local chart = {
		type = 'line',
		data = {
			datasets = {},
			labels = date_labels
		},
		options = {
			scales = {
				xAxes = {
					{
						type = 'time',
						distribution = 'linear'
					}
				}
			}
		}
	}
	for n,i in ipairs(datasets) do
		local dd = {}
		for m,j in ipairs(date_labels_iso) do
			table.insert(dd, { t = j, y = i[1][m] })
		end
		table.insert(chart.data.datasets, {
					label = i[2],
					showLine = true,
					fill = false,
					backgroundColor = tostring(qualitative[(n % #qualitative) + 1]:fade(0.2)),
					borderColor = tostring(qualitative[(n % #qualitative) + 1]),
					data = dd
				})
	end
	
	return chart
end

function p.supportTickets()
	local data = {2155,1917,1904,1710,1892,1851,2304,2544,2377,2363,2131,2071,2383,2532,3377,2371,2737,2123,2097,1976,2135,2015,1880,1828,1727,1764,1808,1683,1654,1839,1851,1948,2127,1972,1886,1861,2402,2666,2350,2288,2200,2410,2023,2255,2425,2346,2055,2125,2279,2228,2120,1870,2076,4925,5167,5303,7655,6598,6768,7109,6364,5244,5227,5023,4379,2186}
	return p.template({
		{data, 'Support tickets'}
	})
end

function p.accountRecoveryAppeals()
	local data = {4595,4420,4587,4484,4378,4629,4843,4732,4863,4919,4738,4998,6059,5465,5597,5262,5327,5290,5448,5043,4740,4789,4748,5021,4635,4492,4523,2130,4366,4403,4637,4298,4469,4243,4148,3928,4874,5234,4814,5072,5323,5054,5220,5961,6413,5656,4962,5080,4997,4663,4907,4882,4700,20777,18707,13423,5647,4186,3395,2644,3030,2504,2594,2560,2538,4660}
	return p.template({
		{data, 'Account recovery appeals'}
	})
end

function p.offensiveNames()
	local data_total = {2122,1709,1911,1693,1324,1824,1641,1765,1900,2045,2062,1944,2133,1792,2598,2007,2657,2440,2189,3705,2234,2100,2173,2044,2273,1907,2051,1778,2049,1700,1788,2018,2193,1881,1953,2017,2190,2182,2812,2027,3474,2897,2870,2849,3188,2943,2863,2276,3304,3056,2830,2723,2786,3746,5345,5644,4487,4321,4286,4039,3559,3613,3376,3638,3197,2868}
	local data_disregarded = {1871,1532,1754,1520,1095,1533,1475,1540,1741,1824,1845,1752,1954,1582,2308,1858,2414,2244,2058,1927,2004,1804,1943,1777,1939,1736,1947,1612,1879,1454,1648,1895,1963,1710,1789,1772,1958,1989,2602,2027,3227,2623,2654,2468,3028,2468,2621,2022,2912,2748,2416,2112,2290,3025,4370,4636,3678,3528,3731,3274,2951,3286,2858,3175,2630,2172}
	local data_tackled = {251,177,156,171,228,291,166,225,158,221,217,191,179,210,290,148,243,195,130,216,229,295,230,267,334,171,103,165,169,245,140,122,230,170,163,245,232,192,209,159,247,274,214,381,160,472,242,254,391,308,414,611,495,721,974,1006,809,793,555,763,608,326,518,506,566,694}
	local data_staff_impersonation = {0,0,1,2,1,0,0,0,1,0,0,1,0,0,0,1,0,1,1,1,1,1,0,0,0,0,1,1,1,1,0,1,0,1,1,0,0,1,1,0,0,0,2,0,0,3,0,0,1,0,0,0,1,0,1,2,0,0,0,2,0,1,0,2,1,2}
	return p.template({
		{data_total, 'Total reports'},
		{data_disregarded, 'No action taken'},
		{data_tackled, 'Offensive'},
		{data_staff_impersonation, 'Staff impersonation'}
	})
end

function p.offenceAppeals()
	local data_total = {100,42,54,77,92,90,80,92,106,74,87,75,113,95,110,113,116,101,122,125,123,115,99,97,127,111,105,61,65,80,75,76,77,83,58,73,68,108,80,132,114,105,86,99,96,98,106,107,88,84,105,73,81,122,131,127,145,132,139,130,93,111,92,90,94,85}
	local data_granted = {39,24,21,21,34,34,27,32,34,22,27,31,32,28,41,39,47,22,45,49,52,40,36,42,55,53,53,17,30,46,32,30,39,36,19,25,34,54,34,82,58,64,36,39,53,32,46,42,39,41,42,23,41,54,45,33,49,39,45,54,19,23,24,22,43,33}
	local data_denied = {60,18,30,54,57,55,53,59,72,48,55,44,76,65,69,68,65,76,77,72,65,71,59,53,67,57,47,43,32,34,39,45,38,43,37,45,33,49,44,43,51,40,48,57,42,61,51,63,49,43,61,49,40,59,73,86,91,89,91,67,71,79,65,62,48,52}
	local data_grant_secure = {1,0,3,2,1,1,0,1,0,4,5,0,5,2,0,6,4,3,0,4,6,4,4,2,5,1,5,1,3,1,4,1,0,4,2,3,1,5,2,7,5,1,2,3,1,5,9,2,0,0,2,1,0,9,13,8,5,4,3,9,3,9,3,6,3,0}
	return p.template({
		{data_total, 'Total appeals'},
		{data_granted, 'Grant Appeal'},
		{data_denied, 'Deny Appeal'},
		{data_grant_secure, 'Grant + Secure account'}
	})
end

function p.tweets()
	local data = {1296,1326,1391,1168,967,917,935,1042,1058,920,844,787,1168,1188,1128,1221,1172,1151,1021,1141,1156,1078,1015,990,949,851,897,822,714,770,1025,1016,917,778,814,802,822,1911,907,972,1000,1047,939,962,1146,1019,958,1250,983,893,866,839,760,1298,1402,1216,1062,998,1125,1129,1040,672,986,1080,816,967}
	return p.template({
		{data, 'Tweets received'}
	})
end

function p.banAppealsReceived()
	local data = {null,null,2774,2801,2786,2941,2865,3158,3234,3372,3265,2844,4009,3967,4294,3661,3948,3930,4205,4121,4136,3970,3880,4166,4255,3793,3856,3245,2290,3197,3683,4135,4388,3819,3786,3753,3889,3889,3760,4729,4498,4352,5129,5739,7901,6930,6538,6234,6036,4783,5030,5244,4436,12590,11344,8159,7492,7499,6281,6117,5138,2490,3664,3842,1926,3871}
	return p.template({
		{data, 'Ban appeals received'}
	})
end

function p.replyTime()
	local data_hours_1 = {41,41,35,42,42,36,34,28,26,36,40,37,35,35,33,36,35,12,32,35,28,35,32,40,36,35,35,35,45,34,19,20,18,15,10,26,13,14,9,20,22,18,21,25,20,15,13,18,14,22,20,23,22,34,21,23,18,19,19,33,27,15,11,12,11,14}
	local data_hours_12 = {89,88,87,89,91,91,87,86,87,90,89,90,88,87,85,85,84,44,85,85,84,85,89,87,89,85,85,85,92,98,68,64,60,64,54,73,56,49,55,83,84,69,85,86,82,55,56,62,56,72,67,75,73,81,71,62,66,72,70,85,74,53,48,36,45,51}
	local data_hours_24 = {98,98,98,98,99,99,97,95,98,98,98,99,97,96,99,97,97,79,96,97,95,97,99,98,97,97,97,97,94,99,80,75,93,92,88,96,93,89,88,97,98,81,97,98,96,66,65,73,65,87,78,85,82,93,81,67,81,86,79,91,80,85,89,66,74,76}
	local data_hours_48 = {99,99,99,100,100,100,98,98,99,99,100,100,99,98,99,99,99,95,98,99,98,99,100,100,99,99,99,99,100,100,87,84,99,99,99,100,100,98,99,99,99,94,98,99,99,68,66,74,66,96,96,98,92,95,82,68,84,89,82,92,82,94,96,85,79,79}
	return p.template({
		{data_hours_1, '1 hour'},
		{data_hours_12, '12 hours'},
		{data_hours_24, '24 hours'},
		{data_hours_48, '48 hours'}
	})
end

function p.replyNumber()
	local data_replies_1 = {76,74,75,76,74,73,72,73,70,72,74,74,72,73,73,73,71,77,73,74,73,74,74,72,71,75,75,73,73,76,76,77,71,73,70,73,73,75,74,74,74,77,76,77,77,75,76,75,77,74,75,74,75,80,80,82,77,80,78,77,73,72,77,76,74,73}
	local data_replies_2 = {17,19,18,18,20,20,21,19,20,19,20,19,20,20,18,20,20,18,19,19,20,18,19,21,22,18,18,20,19,18,18,16,22,21,21,19,20,18,18,19,20,18,18,17,17,20,17,18,16,19,18,20,19,15,16,25,18,15,17,18,22,19,18,19,19,18}
	local data_replies_more = {7,7,7,6,6,7,7,9,10,10,6,8,7,7,10,10,9,6,8,7,7,8,7,7,7,7,7,7,8,6,6,8,7,6,8,8,7,7,8,7,6,5,7,6,6,5,7,7,6,7,7,6,6,5,4,4,5,5,5,5,5,9,5,6,7,6}
	return p.template({
		{data_replies_1, '1 reply'},
		{data_replies_2, '2 replies'},
		{data_replies_more, '3+ replies'}
	})
end
function p.topViewed()
	local data_account_bans = {8268,8246,7994,8377,7758,7824,8774,8624,8748,9037,8981,8384,11169,10341,9911,9033,9259,8983,9779,9935,9446,9369,9145,9145,9695,8395,8425,7343,6302,7328,8282,9558,9262,8264,8289,8002,8423,null,8502,11049,11887,10947,13731,18606,31994,26982,23548,21252,20154,15291,17752,18778,15224,49342,44939,18123,26349,26922,24446,24446,19353,13620,23856,24327,17805,20545}
	local data_contact_cs = {null,null,null,null,3613,3648,3949,4067,null,4041,null,3763,null,null,null,4030,null,null,null,null,null,null,null,null,null,null,null,null,null,null,null,null,null,null,null,null,null,null,null,null,null,null,null,null,null,null,null,null,null,null,null,null,null,null,null,null,null,null,null,null,null,null,null,null,null,null}
	local data_rs_auth = {null,null,null,null,null,null,null,null,null,null,null,null,null,null,null,null,null,null,null,null,null,null,null,null,null,null,null,null,null,null,null,null,null,null,null,null,null,11180,null,null,null,null,null,null,null,null,null,null,null,null,null,null,9516,null,null,null,null,null,null,null,null,null,null,null,null,null}
	local data_acc_sec_tips = {null,null,null,null,null,null,null,null,null,null,null,null,null,null,null,null,null,null,null,null,null,null,null,null,null,null,null,null,null,null,null,null,null,null,null,null,null,9905,null,null,null,null,null,null,null,null,null,null,null,null,null,null,null,null,null,null,null,null,null,null,null,null,null,null,null,null}
	local data_lootscape = {4252,3709,null,null,null,null,null,null,null,null,4372,null,null,null,null,null,null,null,null,null,null,null,null,null,null,null,null,null,null,null,null,null,null,null,null,null,null,null,null,null,null,null,null,null,null,null,null,null,null,null,null,null,null,null,null,null,null,null,null,null,null,null,null,null,null,null}
	local data_acc_locked = {null,null,null,null,null,null,null,null,null,null,null,null,null,null,null,null,null,null,null,null,null,null,null,null,null,null,null,null,null,null,null,null,null,null,null,null,null,null,null,null,4777,null,5052,8466,10922,10029,7425,6890,7799,7062,7891,8150,7556,45177,33263,11747,14944,14814,11881,11881,10569,7941,9748,9801,10064,11247}
	local data_hijacked = {3685,3703,3706,3493,null,null,3811,3915,3898,null,null,null,4532,4702,4631,null,4184,3900,3773,3905,4115,4017,3837,3837,3338,null,null,2966,null,3159,3432,4273,3997,3920,3698,3339,3741,null,3886,3777,null,null,null,4458,5868,4942,4209,4993,4983,null,null,null,null,null,null,null,null,null,null,null,null,null,null,null,null,null}
	local data_rs_auth_mobile = {null,null,null,null,null,null,null,null,null,null,null,null,null,null,null,null,null,null,null,null,null,null,null,null,null,null,null,null,null,null,null,null,null,null,null,null,null,null,null,null,null,null,null,null,null,null,null,null,null,null,null,null,null,null,null,null,null,8843,null,null,null,null,null,null,null,null}
	local data_cant_login = {null,null,null,null,null,null,null,null,null,null,null,null,null,null,null,null,null,null,null,null,null,null,null,null,null,null,null,null,null,null,null,null,null,null,null,null,null,null,null,null,null,null,null,null,null,null,null,null,null,null,null,null,null,null,null,null,8129,null,null,null,null,null,null,null,null,null}
	local data_appeal_ban = {null,null,null,null,null,null,null,null,null,null,null,null,null,null,null,null,null,null,null,null,null,null,null,null,null,null,null,null,null,null,null,null,null,null,null,null,null,null,null,null,null,null,null,null,null,null,null,null,null,null,null,null,null,null,null,null,null,null,null,null,null,6696,10561,10690,8096,9543}
	local data_osrs_offline = {null,null,null,null,null,null,null,null,null,null,null,null,null,null,null,null,null,null,null,null,null,null,null,null,null,null,null,null,null,null,null,null,null,null,null,null,null,27278,null,null,null,null,null,null,null,null,null,null,null,null,null,null,null,null,null,null,null,null,null,null,null,null,null,null,null,null}
	local data_osrs_mobile_faq = {null,null,null,null,null,null,null,null,null,null,null,null,null,null,null,null,null,null,null,null,null,null,null,null,null,null,null,null,null,null,null,null,null,null,null,null,null,null,null,null,null,null,null,null,null,null,null,null,null,5607,6553,6274,null,32543,null,null,null,null,null,null,null,null,null,null,null,null}
	local data_cancel_subscription = {null,null,null,3411,3383,3547,null,null,null,null,null,null,null,null,null,4009,null,null,null,3544,3913,3539,3536,3536,3221,3500,3708,3228,3405,3429,3270,null,null,3248,3120,3303,3794,null,3576,null,null,null,null,null,null,null,null,null,null,null,null,null,null,null,null,null,null,null,7456,7456,7573,null,null,null,null,null}
	local data_forgotten_login = {null,null,null,null,null,null,null,null,null,null,null,null,null,null,null,null,null,null,null,null,null,null,null,null,null,null,null,null,null,null,null,null,null,null,null,null,null,null,null,null,null,null,null,null,null,null,null,null,null,null,null,null,null,null,19865,6857,null,null,null,null,null,null,null,null,null,null}
	local data_chelper_team = {null,null,null,null,null,null,null,null,null,null,null,null,null,null,null,null,null,null,null,null,null,null,null,null,null,null,null,null,3652,null,null,null,null,null,null,null,null,null,null,null,null,null,null,null,null,null,null,null,null,null,null,null,null,null,null,null,null,null,null,null,null,null,null,null,null,null}
	local data_client_issues = {null,null,null,null,null,null,null,null,null,null,null,null,null,null,null,null,4072,null,null,null,null,null,null,null,null,null,null,null,null,null,null,null,null,null,null,null,null,null,null,null,null,null,null,null,null,null,null,null,null,null,null,null,null,null,null,null,null,null,null,null,null,null,null,null,null,null}
	local data_forgotten_email = {null,null,null,null,null,null,null,null,4129,3996,3584,3843,4705,4479,null,null,null,3679,3679,null,null,null,null,null,null,3239,null,null,null,null,null,null,null,null,null,null,null,null,null,null,3690,null,null,null,null,null,null,null,null,null,null,null,null,null,null,null,null,null,null,null,null,null,null,null,null,null}
	local data_price_increase = {null,null,null,null,null,null,null,null,null,null,null,null,null,null,null,null,null,null,null,null,null,null,null,null,null,null,3733,null,null,null,null,null,4578,null,null,null,null,null,null,null,null,null,null,null,null,null,null,null,null,null,null,null,null,null,null,null,null,null,null,null,null,null,null,null,null,null}
	local data_twitch_prime_faq = {null,null,null,null,null,null,null,null,null,null,null,null,null,null,null,null,null,null,null,null,null,null,null,null,null,null,null,null,null,null,null,null,null,null,null,null,null,null,null,4190,null,6136,null,null,null,null,null,null,null,null,null,null,null,null,null,null,null,null,null,null,null,null,null,null,null,null}
	-- local data_ = {}
	return p.template({
		{data_account_bans, 'Account bans'},
		{data_contact_cs, 'Contact customer support'},
		{data_rs_auth, 'RuneScape Authenticator'},
		{data_acc_sec_tips, 'Account security tips'},
		{data_lootscape, 'LootScape'},
		{data_acc_locked, 'My account is locked'},
		{data_hijacked, 'Hijacked account'},
		{data_rs_auth_mobile, 'Setting up RS Authenticator Mobile'},
		{data_cant_login, 'Can\'t log in?'},
		{data_appeal_ban, 'Appeal a ban'},
		{data_osrs_offline, 'OSRS offline *Resolved*'},
		{data_osrs_mobile_faq, 'OSRS Mobile FAQ'},
		{data_cancel_subscription, 'Cancel subscription'},
		{data_forgotten_login, 'Forgotten login'},
		{data_chelper_team, 'Community Helper team'},
		{data_client_issues, 'Common client issues and how to resolve them'},
		{data_forgotten_email, 'Forgotten registered email'},
		{data_price_increase, 'Price increase'},
		{data_twitch_prime_faq, 'Twitch Prime FAQ'}
	})
end



function p.searchTerms()
	local data_contact = {129,118,148,139,143,135,159,null,159,162,122,145,186,178,144,144,144,127,122,108,125,137,131,131,107,94,105,106,89,114,131,139,120,117,119,124,null,null,131,148,157,147,147,161,217,223,186,206,181,183,161,166,155,543,574,218,350,327,237,237,238,209,218,223,134,172}
	local data_ban = {129,null,119,111,108,122,null,145,null,137,131,null,130,null,130,126,null,142,158,105,117,125,146,146,null,88,106,98,null,null,null,142,null,104,115,116,152,null,null,143,139,null,171,170,184,183,null,149,null,null,null,135,null,null,null,null,null,null,null,null,null,null,null,null,null,null}
	local data_sec_computer = {null,null,null,null,null,null,null,null,null,null,null,null,null,null,null,null,null,null,null,null,null,null,null,null,null,null,null,null,null,null,null,null,null,null,null,null,null,174,null,null,null,null,null,null,null,null,null,null,null,null,null,null,null,null,null,null,null,null,null,null,null,null,null,null,null,null}
	local data_email = {null,113,101,null,null,null,110,136,131,null,null,115,null,137,null,null,126,null,null,null,null,null,null,null,null,null,null,null,null,null,null,null,102,null,null,null,null,null,null,null,null,null,null,null,null,null,null,null,null,null,null,null,null,null,null,null,null,230,156,156,147,137,142,null,null,null}
	local data_banned = {null,null,null,null,null,null,null,null,null,null,null,null,null,null,null,null,null,null,null,null,null,null,null,null,144,null,null,null,115,85,126,null,null,null,null,null,null,null,null,null,null,null,null,null,null,null,191,null,171,148,151,null,null,455,null,null,null,null,null,null,null,null,null,null,null,null}
	local data_auth = {null,null,null,null,null,null,null,null,null,null,null,null,null,null,null,null,null,null,null,null,null,null,null,null,null,null,null,null,null,null,null,null,null,null,null,null,178,231,144,null,null,143,null,null,null,null,null,null,null,null,null,null,136,null,null,null,null,null,null,null,null,null,null,null,null,null}
	local data_del_acc = {null,null,null,null,null,null,null,null,null,null,null,null,null,null,null,null,null,null,null,null,null,null,null,null,null,null,null,null,null,null,null,null,null,null,null,null,null,null,null,null,null,null,null,null,null,null,null,null,null,null,null,null,null,null,363,144,207,null,null,null,null,null,null,150,129,106}
	local data_hacked = {162,140,null,119,113,114,106,152,161,135,138,164,168,202,178,150,150,125,144,162,183,148,143,143,162,113,95,122,128,159,144,174,188,211,223,194,182,194,191,234,197,206,197,190,201,256,226,334,322,321,276,268,239,477,519,330,531,536,403,403,396,334,271,278,226,222}
	return p.template({
		{data_contact, 'contact'},
		{data_ban, 'ban'},
		{data_sec_computer, 'securing your computer'},
		{data_email, 'email'},
		{data_banned, 'banned'},
		{data_auth, 'authenticator'},
		{data_del_acc, 'delete account'},
		{data_hacked, 'hacked'}
	})
end

function p.antiCheatingBans()
	local data_total_temp_ban = {2450,1599,2782,5558,4773,3664,1277,1548,3211,720,370,110,632,459,382,371,402,366,1315,1489,1333,1309,1067,1217,1606,1390,1288,661,426,1658,1634,1748,2613,1740,1568,1399,1198,937,1355,2183,1499,1523,2254,1718,2798,2573,1955,1335,1521,1039,1051,2224,1376,1872,904,734,2023,1679,1763,2084,1508,943,2566,2073,1368,2061}
	local data_total_perm_ban = {244906,172000,287674,977668,843028,604936,229587,251041,419405,108681,83345,77604,231739,200787,217634,224471,209392,241517,196380,180698,216368,228424,95470,100615,112371,95049,120086,84735,62660,103421,92178,94218,69247,71164,83122,94892,83565,70694,72172,98450,94689,83455,100460,87010,174985,71523,76606,85072,66976,55888,46109,75168,57925,71305,26708,89731,108114,109134,259117,150689,117520,74579,155640,98892,127389,182076}
	local data_rs_temp_ban = {1076,631,1082,2557,2012,1514,615,552,1471,455,370,106,631,457,380,370,402,366,347,557,470,378,354,341,589,541,492,464,218,511,413,521,1027,994,608,501,381,368,559,1114,674,392,416,1174,914,938,882,588,535,620,426,870,594,911,298,450,833,360,696,936,403,662,997,445,310,488}
	local data_rs_perm_ban = {152912,109922,190442,707547,613758,441502,166372,183198,317596,78627,60558,58421,159912,138010,137221,159165,153461,155987,121233,104263,139834,148027,18934,12836,13619,8505,10795,13018,11991,21502,21830,20672,27403,26228,28157,42683,32801,29746,17291,33740,31296,18143,26838,23365,75372,12098,15881,17142,11745,13859,13001,23341,11076,10158,3994,8621,12280,6161,117592,10278,4085,5511,1780,1237,5170,6267}
	local data_osrs_temp_ban = {1374,968,1700,3001,2761,2150,662,996,1740,265,0,4,1,2,2,1,0,0,968,932,863,931,713,876,1017,849,796,197,208,1147,1221,1237,1586,746,960,898,817,569,796,1069,825,1131,1838,544,1884,1635,1073,747,986,419,625,1354,782,961,606,284,1190,1319,1067,1148,1105,281,1569,1628,1058,1573}
	local data_osrs_perm_ban = {91994,62078,97232,270121,229270,163434,63215,67843,101809,30054,22789,19183,71827,62777,80413,65306,55931,65295,75147,76435,76534,80397,76536,87779,98752,86544,109291,71717,50669,81919,70348,73546,41844,45936,54965,52209,50764,40948,54881,64710,63393,65312,73622,63645,99613,59425,63725,67930,55231,42029,33108,51827,46849,61147,22714,81110,95834,102973,141525,140411,113435,69068,153860,97655,122219,175809}
	return p.template({
		{data_total_temp_ban, 'Total temp bans'},
		{data_total_perm_ban, 'Total perm bans'},
		{data_rs_temp_ban, 'RS3 temp bans'},
		{data_rs_perm_ban, 'RS3 perm bans'},
		{data_osrs_temp_ban, 'OSRS temp bans'},
		{data_osrs_perm_ban, 'OSRS perm bans'},
	})
end

return p
-- </nowiki>