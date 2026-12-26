extends RefCounted
## Saturday's post. IDs are stable room accessions, independent of shelf
## policy and the free-play spill. Each third letter asks for a complete lot.
const MAIL = [
	[ # Sounding Hall
		{
			"from": "Ned, lamp room", "subject": "A light on the hill",
			"body": "Kit, may I consult Lightship Charts and Lighthouse Drawings on Saturday? My model of the old light has a window facing the hill.",
			"ids": [15, 514],
			"reply": "Much obliged. I’ve left that pane loose. The retired keepers have each promised to come and tell me which way it faced."
		},
		{
			"from": "Jo, village school", "subject": "A bird with yellow boots",
			"body": "Our youngest saw a bird in yellow boots on the mud. Could we look through Estuary Birds, Island Birds and Coastal Birds when you open?",
			"ids": [660, 1200, 516],
			"reply": "Thank you for finding all three. Freddie has drawn the feet to scale on the back of this note. You may need to unfold it."
		},
		{
			"from": "May, ferry office", "subject": "The end by the draught",
			"body": "Could you have all seven shades of Rose 002 on view for opening day? I’m copying Nell’s ferry cushion and I can’t tell where her cotton changes.",
			"ids": [247, 248, 249, 250, 251, 252, 253],
			"reply": "That’s the lot, thank you. We’ll bring the cushion to compare. There’s a passenger who catches the early boat just to sit on that end."
		}
	],
	[ # The Novelist’s Walk
		{
			"from": "Tom, dawn boat", "subject": "One chapter each way",
			"body": "We’re choosing our first book to read aloud. Could Winter Station, Last House and Last Voyage be on the shelves when the dawn boat gets in?",
			"ids": [1, 432, 1336],
			"reply": "Thanks, Kit. I’ll try the first page of each. We’ve agreed a book with more than four speaking parts gets a second reader."
		},
		{
			"from": "Ivy, parish players", "subject": "A bell in the wings",
			"body": "Our theatre fits behind two sheets. Could I borrow Twilight Theatre, Wooden Door and Broken Bell on opening day to try a scene told in sounds?",
			"ids": [6, 467, 980],
			"reply": "Thank you. A hinge, a handbell and two coconut shells are waiting. The lad playing the door has asked to be named on the bill."
		},
		{
			"from": "Ada, ticket office", "subject": "Long enough to show",
			"body": "Kit, I’d like to match my bookmark threads to the seven linen shades in Berry 066. One colour for each day when the reading boats start again.",
			"ids": [1115, 1116, 1117, 1118, 1119, 1120, 1121],
			"reply": "Thank you, Kit. I’ve cut seven lengths of card to wind my samples round. I’ll make Sunday’s the longest. It does the night crossing too."
		}
	],
	[ # Dye Loft
		{
			"from": "Len, boat shed", "subject": "Two elbows",
			"body": "Could we see Winter Patterns and the Lagoon skeins from lots 153 and 154? My sleeves stop at the elbows. I’d like cuffs I can take off.",
			"ids": [18, 347, 352],
			"reply": "Thank you kindly. I’ll bring the old jersey in on Saturday. I can do the measuring myself this time, provided someone holds the other end."
		},
		{
			"from": "Ruth, sail loft", "subject": "A left-handed loom",
			"body": "My mother’s loom has its handles on the left. For the opening, could you find Handloom Drawings, Loom Charts and the Weft Manual?",
			"ids": [3, 43, 100],
			"reply": "Much appreciated. We’ve made a little working copy to bring along. Mum says she’ll sit on the other side to show us how it’s done."
		},
		{
			"from": "Bess, wool stall", "subject": "The dyer’s son",
			"body": "The dyer’s son is coming to the opening. Could we see all seven shades of Lapis 159? He knows his father’s wool by the way the blue fades.",
			"ids": [386, 387, 388, 389, 390, 391, 392],
			"reply": "Thanks for keeping that run together. He’s bringing a strip his father nailed inside the door, half in the sun and half behind the hinge."
		}
	],
	[ # The Games Room
		{
			"from": "Pearl, school club", "subject": "A short game before tea",
			"body": "Can we have Junior Tactics, Saturday Puzzles and Players’ Rules on the shelves? Our youngest players want to run a table at the opening.",
			"ids": [19, 63, 96],
			"reply": "Thank you. The children have elected a referee and an assistant referee. That leaves two to play, which is about right."
		},
		{
			"from": "Gil, joiner", "subject": "Four little rattles",
			"body": "May I try the six-sided dice from Smelter House, Ink House, Harrier House and Forge House on Saturday? I’m testing the sound of a new dish.",
			"ids": [283, 297, 304, 311],
			"reply": "Thanks for finding all four. I’ve made the lining lift out. Mrs Pike may have the bare wood on Tuesdays and the chess players their peace on Fridays."
		},
		{
			"from": "Mrs Pike", "subject": "A chair for the seventh",
			"body": "Finch House, if you please. All seven wooden dice in their drawer by Saturday. We draw one each to decide who keeps the minutes.",
			"ids": [289, 290, 291, 292, 293, 294, 295],
			"reply": "Thank you. Bert says he can pick out the twenty by touch. He may like to know we have voted to give the minutes to the twenty."
		}
	],
	[ # County Archive
		{
			"from": "Ada, ticket office", "subject": "The name on the fold",
			"body": "One line of the flood list ends in ‘Bell’. May I check the Port Ledgers against Parish Registers and Census Records when the doors open?",
			"ids": [243, 158, 564],
			"reply": "Thank you for the trouble. I’ve had word from the spit. There were two Bell households there, and both have sent someone to read with me."
		},
		{
			"from": "Rose, footpath warden", "subject": "A path under the rails",
			"body": "Is there still a way under the railway at the old mill? Could you find Railway Plans, Estate Plans and Village Maps for our walk home on Saturday?",
			"ids": [555, 1023, 1224],
			"reply": "Thanks, Kit. We’ll take the road in and trace the old route on paper over tea. The miller’s grandson has offered to lead us home."
		},
		{
			"from": "Mina, vestry clerk", "subject": "Seven loops of linen",
			"body": "Please find the whole of Fern 246 for Saturday. I’m matching seven linen ties from the flood papers and the ends tucked inside still have colour.",
			"ids": [1355, 1356, 1357, 1358, 1359, 1360, 1361],
			"reply": "Thank you. I’ve folded seven paper sleeves to carry the old ties. Each has the name of a cottage and a little map to its gate."
		}
	],
	[ # The Observatory
		{
			"from": "Cal, pier watch", "subject": "Where the sun came up",
			"body": "On opening day may I consult Morning Tables, Horizon Tables and the Nautical Almanac? I want to mark midsummer sunrise on a plan of the old pier.",
			"ids": [5, 689, 1000],
			"reply": "Many thanks. I’ll bring the plan in a long tube. It shows the end of the pier exactly where Nell said it was, out past the red buoy."
		},
		{
			"from": "Jo, village school", "subject": "The school moon",
			"body": "Please have Lunar Sketches and Lunar Photographs ready for the class. We’ve drawn the moon from the school steps every clear night this month.",
			"ids": [1461, 1524],
			"reply": "Thank you. Two children have drawn the same crater and given it different names. We’re bringing both maps and an eraser, just in case."
		},
		{
			"from": "Nora, night class", "subject": "Seven points of brass",
			"body": "May we see all seven brass dice from Winter View on Saturday? I want the class to lay out the Plough on a cloth and find north from the pointers.",
			"ids": [931, 932, 933, 934, 935, 936, 937],
			"reply": "Much obliged. The cloth is an old navy skirt of mine. I’ve left a button sewn on at the top so we can check where we put the Pole Star."
		}
	],
	[ # Cabinet of Rarities
		{
			"from": "Gil, joiner", "subject": "A tray without its coins",
			"body": "Could I see County Furniture, Brass Medallions and the Silver Catalogue when you open? I’m making a copy of the old coin tray for the school.",
			"ids": [419, 430, 683],
			"reply": "Thank you. The pupils have been out measuring the diameters of pennies. The hollows will take wooden counters with their own faces on."
		},
		{
			"from": "Nan, quay cottages", "subject": "Names for two pictures",
			"body": "Please have Maritime Watercolours and Village Watercolours ready. My aunts painted the same bend from opposite banks. Neither signed a thing.",
			"ids": [92, 308],
			"reply": "Bless you for finding both. I’m bringing a photograph of their easels. One has a fishing basket slung between the legs for a little dog."
		},
		{
			"from": "Flo, cabinet shop", "subject": "One piece of pear wood",
			"body": "Could the Dahlia Wood set be in its drawer on Saturday? My apprentice thinks all seven fruitwood dice were cut from one block of pear.",
			"ids": [804, 805, 806, 807, 808, 809, 810],
			"reply": "Thank you, Kit. He’s made a little paper scale to lay beside the grain. He used to spend his breaks whittling the corners off everything."
		}
	],
	[ # Great Reading Room
		{
			"from": "Rose, footpath warden", "subject": "Three walks from the door",
			"body": "Can we consult River Paths, Village Walks and Shore Walks on Saturday? We’d like a long walk, a short walk and one that stays dry at high tide.",
			"ids": [5, 385, 1489],
			"reply": "Thanks for making room. We’ve put a kettle at the end of each route. On the short walk you ought to hear it boiling from the start."
		},
		{
			"from": "Tom, dawn boat", "subject": "A chorus on the crossing",
			"body": "Our passengers want to sing you in. May we see Country Ballads, Seaside Ballads and Harbour Poems to pick something new for the trip back?",
			"ids": [590, 662, 1175],
			"reply": "Thank you. I’ll keep the middle bench free for the singers. The ferryman asks that we stop before the last verse so he can call the landing."
		},
		{
			"from": "Mrs Pike", "subject": "A captain for Port Kit",
			"body": "Kit, will you see that all seven Sable Bridge dice are ready for the long table? We mean to play your ferry game the minute the doors open.",
			"ids": [804, 805, 806, 807, 808, 809, 810],
			"reply": "Thank you, Captain. I’ve found your old rules. You travel free, tea goes out on the first crossing and I shall bring enough saucers for us all."
		}
	]
]
