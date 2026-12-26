extends RefCounted

static func get_intro_lines() -> Array:
	return [
		{"speaker":"rasta","left_character":"aatrin","right_character":"rasta","expression":"worried","text":"آترین... صدام رو داری؟ ترمه روشن شده؟"},
		{"speaker":"aatrin","left_character":"aatrin","right_character":"rasta","kind":"thought","expression":"surprised","text":"رستا؟ شش ساله همه می‌گن تو هیچ‌وقت وجود نداشتی. کجایی؟"},
		{"speaker":"rasta","left_character":"aatrin","right_character":"rasta","expression":"determined","text":"زیر برج شرقی، مُهر نام رو پیدا کن. تا وقتی روشن نشه، راه آینه‌سرا رو نمی‌بینی. به هرکسی هم اعتماد نکن."},
		{"speaker":"tarme","left_character":"aatrin","right_character":"tarme","expression":"worried","text":"پیام قطع شد. دو سرنخ باقی مانده؛ دنبال نشانی آینه‌سرا برویم یا حافظه‌ام را بررسی کنیم؟"},
		{
			"speaker":"tarme","kind":"choice","expression":"worried",
			"text":"کدام سرنخ را اول دنبال کنیم؟",
			"choices":[
				{"id":"seek_rasta","text":"ردّ آینه‌سرا را پیدا کنیم.","response":{"speaker":"tarme","expression":"determined","text":"پس از برج شرقی شروع می‌کنیم. شاید مُهر نام مختصات رستا را نگه داشته باشد."}},
				{"id":"inspect_tarme","text":"اول فایل‌های حافظه تو را بررسی کنیم.","response":{"speaker":"tarme","expression":"surprised","text":"یک فایل سالم پیدا شد: «مُهر نام». مسیرش در خرابه‌های آذرکوه ثبت شده."}}
			]
		}
	]

static func get_mahdokht_lines(choice_path: String) -> Array:
	var opening := "پس واقعاً دنبال رستا می‌گردی. اسمش را سال‌هاست کسی بلند نگفته."
	if choice_path == "inspect_tarme":
		opening = "این پرنده را می‌شناسم. رستا همیشه می‌گفت حافظه‌اش از هر قفلی جان‌سخت‌تر است."
	return [
		{"speaker":"mahdokht","left_character":"mahdokht","right_character":"aatrin","expression":"worried","text":opening},
		{"speaker":"aatrin","left_character":"aatrin","right_character":"mahdokht","expression":"angry","text":"شما رستا رو می‌شناسید؟ چرا همه اسمش رو انکار می‌کنن؟"},
		{"speaker":"mahdokht","left_character":"mahdokht","right_character":"aatrin","expression":"sad","text":"من ماه‌دختم. فهرست نام‌های پاک‌شده رو پنهان کردم؛ ترسیدم باز کردنش دو جهان رو به هم بریزه. حالا می‌خوام اشتباهم رو جبران کنم."},
		{
			"speaker":"mahdokht","kind":"choice","expression":"determined",
			"text":"برای پیدا کردن فهرست فقط یک سرنخ می‌تونم بدم. کدوم رو می‌خوای؟",
			"choices":[
				{"id":"ask_hidden_list","text":"جای فهرست رو نشونم بده.","response":{"speaker":"mahdokht","expression":"determined","text":"زیر برج شرقیه. سه پژواک خاطره، قفلش رو بیدار می‌کنن. ردّشون رو در دو جهان دنبال کن."}},
				{"id":"ask_guardians","text":"بگو چه کسی مُهرها رو ساخته.","response":{"speaker":"mahdokht","expression":"worried","text":"نگهبان هفتم. نشانش حلقه‌ای شکسته با هفت خطه. اسمش پاک شده، اما ردّش روی سنگ‌ها مونده."}}
			]
		}
	]

static func get_mahdokht_followup_lines(clue_path: String) -> Array:
	var opening := "سه پژواک رو پیدا کردی. حالا مُهرها جواب می‌دن؛ ولی هنوز نمی‌دونیم رستا چرا پشت اون‌ها مونده."
	if clue_path == "ask_guardians":
		opening = "نشان حلقه شکسته رو دیدی؟ پس ردّ نگهبان هفتم رو پیدا کردی. فقط مواظب باش؛ اون هنوز به حقیقت خودش مطمئنه."
	return [
		{"speaker":"mahdokht","left_character":"mahdokht","right_character":"aatrin","expression":"worried","text":opening},
		{"speaker":"aatrin","left_character":"aatrin","right_character":"mahdokht","expression":"determined","text":"دیگه نمی‌خوام فقط دنبال نشونه بگردم. باید بدونم رستا خودش مُهر رو انتخاب کرده یا کسی مجبورش کرده."},
		{
			"speaker":"mahdokht","kind":"choice","expression":"sad",
			"text":"برای روبه‌رو شدن با نگهبان، کدوم پاسخ برات مهم‌تره؟",
			"choices":[
				{"id":"ask_rasta_choice","text":"چرا رستا خودش رو پشت مُهر نگه داشت؟","response":{"speaker":"mahdokht","expression":"sad","text":"رستا نمی‌خواست کسی رو قربانی کنه. خودش موند تا راهی پیدا کنه که نام‌ها بدون شکستن جهان برگردن."}},
				{"id":"ask_mahdokht_fear","text":"تو دقیقاً از چی می‌ترسیدی؟","response":{"speaker":"mahdokht","expression":"worried","text":"از وردان. فکر می‌کرد با شکستن مُهرها می‌تونه دخترش یارا رو برگردونه. اما بهای این کار رو دیگران می‌دادن."}}
			]
		}
	]

static func get_memory_echo(memory_index: int, choice_path: String = "seek_rasta", clue_path: String = "ask_hidden_list") -> Array:
	var lines := [
		"«نام‌ها گم نمی‌شن؛ فقط کسی نیست که صداشون کنه.»",
		"«این مُهر از ما محافظت نمی‌کنه؛ خاطره‌ها رو پشت خودش نگه می‌داره.»",
		"«چراغ خاموش رو به یاد بسپار. شاید راهی غیر از شکستن مُهرها وجود داشته باشه.»",
		"«حلقه شکسته با هفت خط... این نشان را روی دروازهٔ برج شرقی هم دیده بودم.»",
		"«صدای یارا از پشت مُهر می‌آید؛ پس وردان هنوز همهٔ حقیقت را نگفته.»"
	]
	if choice_path == "inspect_tarme" and memory_index == 1:
		lines[0] = "در حافظه ترمه، صدای رستا می‌گه: «من راه برگشت رو پیدا می‌کنم.»"
	elif clue_path == "ask_guardians" and memory_index >= 2:
		lines[1] = "نشان حلقه شکسته با هفت خط کنار نامی دیده می‌شه: وردان."
	var index := clampi(memory_index - 1, 0, lines.size() - 1)
	return [{"speaker":"aatrin","kind":"thought","expression":"determined","text":lines[index]}]

static func get_vardan_lines(clue_path: String = "ask_hidden_list", followup_choice: String = "ask_rasta_choice") -> Array:
	var opening := "پس پژواک‌ها رو پیدا کردی و فهرست رو تا اینجا آوردی."
	if clue_path == "ask_guardians":
		opening = "ماه‌دخت نشون حلقه شکسته رو هم بهت گفته. دیگه نمی‌تونم پشت اسم پاک‌شده پنهان بشم."
	var answer := "رستا خودش پشت مُهر موند تا کسی قربانی نشه."
	if followup_choice == "ask_mahdokht_fear":
		answer = "من می‌خواستم یارا رو با شکستن مُهرها برگردونم. ماه‌دخت درست می‌گه؛ بهای این کار رو مردم می‌دادن."
	return [
		{"speaker":"vardan","left_character":"aatrin","right_character":"vardan","expression":"determined","text":opening},
		{"speaker":"aatrin","left_character":"aatrin","right_character":"vardan","expression":"angry","text":"تو نگهبان هفتمی؟ چرا اسم رستا و یارا توی یک فهرسته؟"},
		{"speaker":"vardan","left_character":"aatrin","right_character":"vardan","expression":"sad","text":"یارا دختر من بود. نامش در خاموشی پاک شد. خواستم مُهرها رو بشکنم؛ اما رستا جلوی من ایستاد."},
		{"speaker":"vardan","kind":"choice","expression":"worried","text":"می‌خوای حقیقت رستا رو بشنوی یا درباره یارا؟","choices":[
			{"id":"vardan_rasta","text":"رستا چرا جلوی تو ایستاد؟","response":{"speaker":"vardan","expression":"sad","text":answer}},
			{"id":"vardan_yara","text":"با شکستن مُهرها چه اتفاقی می‌افته؟","response":{"speaker":"vardan","expression":"worried","text":"مرز دو جهان فرو می‌ریزه. خاطره‌های زندگان هم از هم جدا می‌شن. هنوز راهی پیدا نکردم که کسی قربانی نشه."}}
		]}
	]

static func get_seal_reveal_lines(choice_path: String, clue_path: String = "ask_hidden_list") -> Array:
	var approach := "اول دنبال نام رستا اومدم. حالا می‌فهمم داستان فقط درباره او نیست."
	if choice_path == "inspect_tarme":
		approach = "فایل ترمه درست بود. اینجا همون جاییه که حافظه رستا قفل شده."
	if clue_path == "ask_guardians":
		approach += " نشان هفت‌خطی هم اینجاست."
	return [
		{"speaker":"aatrin","kind":"thought","expression":"determined","text":approach},
		{"speaker":"vardan","left_character":"aatrin","right_character":"vardan","expression":"worried","text":"دست به دفتر نزن. هر نام به خاطره‌ای زنده وصله."},
		{"speaker":"mahdokht","left_character":"mahdokht","right_character":"aatrin","expression":"surprised","text":"چراغ خاموش روشن شد... نگاه کن، نام‌ها هنوز اینجان."},
		{"speaker":"aatrin","kind":"thought","expression":"surprised","text":"رستا... و پایین‌تر، یارا. حالا می‌فهمم چرا هیچ‌کدوم از این دو نفر نمی‌خواستن مُهر شکسته بشه."}
	]
