extends RefCounted
## Level data in tiles (32 px). Rows count down from the top; row 17 is the bottom.
## Player reach: about 3.5 tiles up and 5 across. Keep required gaps <= 4 and steps <= 3.
##   ground  [x, width, top_row]          solid down to the bottom
##   ledges  [x, width, row]              one-way
##   movers  [x_from, x_to, row, period]  4 tiles wide, left edge travels from..to
##   spikes  [x, width, row]    coins [x, count, row]    enemies [kind, x, row, range]
##   parols  [x, row]           taho  [x, row]           signs   [x, row, text]
const ALL := [
	{
		name = "Barangay Maligaya", length = 128, goal = [122, 14],
		intro = ["Lola: \"Apo, bili ka ng suka!\"", "Dinner is adobo, and the vinegar just ran out."],
		ground = [[0,18,14],[21,12,14],[36,10,13],[50,8,14],[58,6,12],[78,16,14],[97,8,13],[108,20,14]],
		ledges = [[8,4,11],[13,4,8.5],[26,4,11],[40,4,10],[82,4,11],[87,4,8.5],[99,4,10]],
		movers = [[65,73,13,6.0]],
		spikes = [[27,2,14],[54,1,14],[90,2,14]],
		coins = [[8.5,4,10],[13.5,4,7.5],[18.5,3,11],[26.5,4,10],[40.5,4,9],[46.5,4,10],[59,5,11],[68,5,10],[82.5,4,10],[87.5,4,7.5],[94,3,10],[99.5,4,9],[105,3,10],[111,6,13]],
		enemies = [["manok",14,14,2.5],["manok",42,13,2.5],["ipis",47.5,9.5,2],["ipis",71,9,3],["manok",84,14,3],["ipis",95.5,10,2],["manok",101,13,3]],
		parols = [[51.5,14],[79.5,14]], taho = [[88.5,7.8]],
		signs = [[3,14,"A / D or arrows: run"],[8,14,"SPACE: jump (hold = higher)"],[22.5,14,"J or X: throw tsinelas!"],[60,12,"Wait for the jeepney"]],
	},
	{
		name = "Rice Terraces", length = 142, goal = [136, 14],
		intro = ["Aling Nena: \"Ay, ubos na ang suka!\"", "Sold out. Try the store past the rice terraces."],
		ground = [[0,12,14],[12,6,12],[18,6,10],[24,5,8],[32,6,9],[41,6,11],[47,5,14],[67,8,13],[75,6,11],[81,6,9],[90,5,9],[109,8,12],[120,6,12],[126,16,14]],
		ledges = [[4,3,11],[33,3,6],[68,4,10],[111,4,9]],
		movers = [[53,62,13,6.5],[96,104,10.5,6.0]],
		spikes = [[34,2,9],[71,2,13],[113,1,12]],
		coins = [[4.5,3,10],[13,4,11],[19,4,9],[25,3,7],[29,3,6],[33.5,3,5],[38,3,7.5],[55,8,10],[68.5,4,9],[76,4,10],[82,4,8],[87,3,6.5],[98,7,7.5],[111.5,4,8],[117,3,9],[127,5,13]],
		enemies = [["duwende",8,14,3],["duwende",21,10,2],["ipis",30.5,6,1.5],["duwende",44,11,2],["ipis",59,8,3],["duwende",78,11,2],["ipis",88.5,6,2],["duwende",92.5,9,1.5],["ipis",102,7,3],["duwende",123,12,2]],
		parols = [[49,14],[91,9],[110,12]], taho = [[34.5,5.3]],
		signs = [[2,14,"Tabi-tabi po... mind the duwende"],[48,14,"The kalabaw goes your way"]],
	},
	{
		name = "Balete Forest", length = 163, goal = [156, 14],
		intro = ["Got the suka! But now it is dark...", "The shortcut home runs through the balete forest."],
		ground = [[0,14,14],[17,4,13],[24,4,12],[31,3,11],[37,12,13],[71,10,14],[95,8,13],[103,5,10],[108,5,7],[116,3,8],[122,4,10],[129,6,13],[147,16,14]],
		ledges = [[41,4,10],[52,3,12],[58,3,10],[64,3,11],[74,4,11],[97,3,10]],
		movers = [[82,90,13.5,6.0],[136,142,13.5,5.0]],
		spikes = [[42,2,13],[76,2,14],[99,1,13],[131.5,1,13]],
		coins = [[14.5,2,11],[21.5,2,10],[28.5,2,9],[41.5,4,9],[52.5,2,11],[58.5,2,9],[64.5,2,10],[74.5,4,10],[84,7,10.5],[104,3,9],[109,3,6],[113.5,2,5],[119.5,2,6],[126,3,8],[137,6,10.5],[148,5,13]],
		enemies = [["tiyanak",9,14,3],["tiyanak",26,12,1.2],["tiyanak",46,13,2],["manananggal",61,7,3],["tiyanak",79,14,1.2],["manananggal",89,9,3],["tiyanak",101.3,13,1],["tiyanak",110.5,7,1.5],["manananggal",125,6,3],["manananggal",141,9,2],["tiyanak",151,14,2]],
		parols = [[38,13],[72,14],[96,13],[129.7,13]], taho = [[43,9.3],[98.5,9.3]],
		signs = [[2,14,"Manananggal take two hits"]],
	},
]
const ENDING := ["Lola: \"Apo... toyo ang sabi ko, hindi suka!\"", "(She says she asked for soy sauce.)"]
