extends RefCounted

# Small original, bottom-anchored stand-ins. Swap either in the scene Inspector.
const SPEAR := [
	"     g      ",
	"    gg      ",
	"   ksssk    ",
	"  kshhsskg  ",
	"  kddddsk g ",
	"  kbwwbk  t ",
	"  kbbbgkk t ",
	" ksbckgggkt ",
	" kbbkkgggkt ",
	"  kcbkgggkt ",
	"  kccckgk t ",
	"  kdddk   t ",
	"  ksksk   t ",
	"  kk kk     ",
]
const RIDER := [
	"        cc             ",
	"      cccck            ",
	"     cc khhk           ",
	"       kshhsk          ",
	"       kddssk         g",
	"      kccgk      k k gg",
	"     kbccckg    kskkg  ",
	"     kbkbggggkkkhkshk  ",
	"    kbbkggggktkswwwsk  ",
	"  kkkcckggggkksuttwwk  ",
	" kddkccckggkkstutkkdk  ",
	" kdktuucckkkututk  k   ",
	"kdktuttucdkttttk       ",
	"kd kttttksktttdk       ",
	"k  kdtttkktttdk        ",
	"   ktdkdddddktk        ",
	"   ktk kdk  kdk        ",
	"  kdk   kdk  kdk       ",
	"  kk    kk   kk        ",
]

static func make(mounted: bool) -> Texture2D:
	var palette := {
		"k":"17212a", "d":"363441", "w":"ffe7c0", "s":"92b0bb", "h":"effafa",
		"t":"805038", "u":"b57a49", "g":"f3bd5b" if mounted else "e5d49e",
		"b":"9b3424" if mounted else "144d75", "c":"ff6942" if mounted else "57d8ff"
	}
	var rows := RIDER if mounted else SPEAR
	var image := Image.create_empty(rows[0].length(), rows.size(), false, Image.FORMAT_RGBA8)
	for y in rows.size():
		for x in rows[y].length():
			var mark: String = rows[y][x]
			if mark != " ":
				image.set_pixel(x, y, Color(palette[mark]))
	return ImageTexture.create_from_image(image)
