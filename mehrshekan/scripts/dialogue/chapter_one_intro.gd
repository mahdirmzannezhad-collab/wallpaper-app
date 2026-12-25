extends RefCounted

static func get_intro_lines() -> Array:
	return [
		{"speaker":"rasta","left_character":"aatrin","right_character":"rasta","kind":"dialogue","expression":"worried","text":"آترین... اگر صدایم را می‌شنوی، یعنی ترمه بالاخره بیدار شده. گوش کن؛ وقت زیادی ندارم."},
		{"speaker":"aatrin","left_character":"aatrin","right_character":"rasta","kind":"thought","expression":"surprised","text":"این صدا... محال است. شش سال است که هیچ‌کس حتی نام رستا را به یاد نمی‌آورد. پس چرا من هنوز صدایش را می‌شناسم؟"},
		{"speaker":"aatrin","left_character":"aatrin","right_character":"rasta","kind":"dialogue","expression":"determined","text":"رستا! کجایی؟ من همه‌جا دنبالت گشتم. چرا حالا بعد از این همه سال پیام فرستادی؟"},
		{"speaker":"tarme","left_character":"aatrin","right_character":"tarme","kind":"dialogue","expression":"surprised","text":"پیام ذخیره‌شده شماره هفتاد و دو. هشدار: حافظه ناقص است. مسیر آینه‌سرا در دسترس نیست."},
		{"speaker":"rasta","left_character":"aatrin","right_character":"rasta","kind":"dialogue","expression":"sad","text":"به خاطراتت اعتماد نکن. مُهر نام را پیدا کن. و آترین... اگر کسی گفت مرا می‌شناسد، پیش از شنیدن حرف‌هایش خوب نگاهش کن."},
		{"speaker":"aatrin","left_character":"aatrin","right_character":"tarme","kind":"thought","expression":"determined","text":"پس از آذرکوه شروع می‌کنم. این بار جواب را پیدا می‌کنم؛ حتی اگر تمام سرزمین بخواهد دوباره فراموشش کند."},
		{
			"speaker":"tarme","kind":"choice","expression":"worried",
			"text":"اتصال ناپایدار است. آخرین پاسخ آترین را ذخیره کنم؟",
			"choices":[
				{"id":"seek_rasta","text":"اول باید بدانم رستا کجاست.","response":{"speaker":"tarme","kind":"dialogue","expression":"sad","text":"مختصات او پاک شده‌اند؛ اما یک نشانه از آینه‌سرا باقی مانده است. دروازه زیر آذرکوه را پیدا کن."}},
				{"id":"inspect_tarme","text":"اول حافظه ترمه را بررسی می‌کنم.","response":{"speaker":"tarme","kind":"dialogue","expression":"surprised","text":"درخواست ثبت شد. یک فایل سالم باقی مانده: «مُهر نام». مسیر آن در خرابه‌های آذرکوه آغاز می‌شود."}}
			]
		},
		{"speaker":"aatrin","kind":"thought","expression":"determined","text":"آذرکوه... پس اولین سرنخ همین‌جاست. این بار اجازه نمی‌دهم حقیقت دوباره پاک شود."}
	]

static func get_mahdokht_lines(choice_path: String) -> Array:
	var opening := "تو هنوز نام رستا را به یاد داری... پس خاموشی بزرگ همه‌چیز را از همه نگرفته است."
	if choice_path == "inspect_tarme":
		opening = "ترمه هنوز روشن است؟ پس رستا راهی پیدا کرده تا بخشی از حافظه‌اش را بیرون از مُهر نگه دارد."
	return [
		{"speaker":"mahdokht","left_character":"mahdokht","right_character":"aatrin","expression":"surprised","text":opening},
		{"speaker":"aatrin","left_character":"aatrin","right_character":"mahdokht","expression":"worried","text":"شما رستا را می‌شناسید؟ همه می‌گویند چنین کسی هیچ‌وقت در آذرکوه زندگی نکرده."},
		{"speaker":"mahdokht","left_character":"mahdokht","right_character":"aatrin","expression":"sad","text":"ماه‌دخت هستم؛ نقشه‌نگار پیشین برج شرقی. نام او را می‌شناختم. من فهرستی را پنهان کردم که قرار بود هیچ‌کس دوباره نبیند."},
		{"speaker":"aatrin","left_character":"aatrin","right_character":"mahdokht","expression":"angry","text":"پس شما هم بخشی از این فراموشی بوده‌اید؟ چرا کمکش نکردید؟"},
		{"speaker":"mahdokht","left_character":"mahdokht","right_character":"aatrin","expression":"worried","text":"از ترس. نگهبانان می‌گفتند اگر نام‌ها بازگردند، مرز دو جهان فرو می‌ریزد. حالا دیگر مطمئن نیستم سکوت، نجاتشان داده باشد."},
		{
			"speaker":"mahdokht","kind":"choice","expression":"sad",
			"text":"می‌توانم فقط یک سرنخ بدهم. چه چیزی را باید بدانی؟",
			"choices":[
				{"id":"ask_hidden_list","text":"دفتر نام‌ها کجاست؟","response":{"speaker":"mahdokht","expression":"determined","text":"زیر برج شرقی؛ درگاهش فقط در جهان سایه دیده می‌شود. سه پژواک خاطره می‌توانند مُهر روی آن را روشن کنند."}},
				{"id":"ask_guardians","text":"چه کسی نگهبانان را هدایت می‌کرد؟","response":{"speaker":"mahdokht","expression":"worried","text":"نامش را از دفتر پاک کردند؛ اما نشانش هنوز روی سنگ‌ها مانده: یک حلقه شکسته با هفت خط. اگر دیدی، به صدایی که از آن می‌آید اعتماد نکن."}}
			]
		},
		{"speaker":"aatrin","kind":"thought","expression":"determined","text":"ماه‌دخت چیزی را پنهان می‌کند؛ اما ترس در صدایش واقعی بود. باید دفتر را پیدا کنم و خودم حقیقت را بخوانم."}
	]

static func get_memory_echo(memory_index: int, choice_path: String = "seek_rasta", clue_path: String = "ask_hidden_list") -> Array:
	var lines := [
		"این صدا از دل سنگ می‌آید... انگار کسی هنوز آن سوی مُهر بیدار است.",
		"اگر مُهرها از ما محافظت می‌کنند، چرا صدای زندانی‌ها را می‌شنوم؟",
		"رستا همیشه می‌گفت هیچ خاطره‌ای بی‌دلیل برنمی‌گردد. باید بفهمم این یکی چه می‌خواهد.",
		"نام یارا... چرا این اسم را می‌شناسم؟ من هرگز کسی به این نام ندیده‌ام.",
		"چراغ خاموش را به خاطر بسپار... شاید راهی هست که مجبور نباشیم چیزی را قربانی کنیم."
	]
	if choice_path == "inspect_tarme" and memory_index == 1:
		lines[0] = "ترمه این صدا را می‌شناسد. وقتی نام رستا را می‌شنود، چشم فیروزه‌ای‌اش برای لحظه‌ای خاموش می‌شود."
	elif choice_path == "inspect_tarme" and memory_index == 2:
		lines[1] = "در حافظه ترمه یک فایل قفل‌شده هست: «نگهبان هفتم». چرا رستا این نام را پاک نکرده؟"
	elif choice_path == "seek_rasta" and memory_index == 2:
		lines[1] = "اگر مُهرها از ما محافظت می‌کنند، چرا رستا از پشت آن‌ها کمک می‌خواهد؟"
	if clue_path == "ask_guardians" and memory_index >= 3:
		lines[2] = "حلقه شکسته با هفت خط... همان نشانی است که ماه‌دخت گفت. شاید وردان یکی از نگهبانان باشد."
	var index := clampi(memory_index - 1, 0, lines.size() - 1)
	return [
		{"speaker":"aatrin","left_character":"aatrin","right_character":"tarme","kind":"thought","expression":"worried" if index < 3 else "determined","text":lines[index],"typing_speed":29.0}
	]

static func get_vardan_lines(clue_path: String = "ask_hidden_list") -> Array:
	var clue_line := "پس دفتر زیر برج شرقی را پیدا کردی. هنوز نمی‌دانی هر نام به چه بهایی پشت این مُهر مانده است."
	if clue_path == "ask_guardians":
		clue_line = "حلقه شکسته را دیدی؟ پس ماه‌دخت نشان مرا هم به تو گفته است. سال‌هاست کسی جرئت نکرده آن را به یاد بیاورد."
	return [
		{"speaker":"vardan","left_character":"aatrin","right_character":"vardan","expression":"determined","text":"سه پژواک را جمع کردی و دروازه را تا اینجا آوردی. درست مثل او..."},
		{"speaker":"vardan","left_character":"aatrin","right_character":"vardan","expression":"worried","text":clue_line},
		{"speaker":"aatrin","left_character":"aatrin","right_character":"vardan","expression":"angry","text":"تو کی هستی؟ چرا نام رستا را می‌دانی؟"},
		{"speaker":"vardan","left_character":"aatrin","right_character":"vardan","expression":"sad","text":"من نگهبان مُهرها بودم. سال‌ها باور داشتم قفل‌کردن خاطره‌ها یعنی محافظت از مردم. حالا فقط می‌دانم پشت این قفل‌ها کسانی مانده‌اند که هنوز صدایمان را می‌شنوند."},
		{"speaker":"aatrin","left_character":"aatrin","right_character":"vardan","expression":"worried","text":"پس چرا در را باز نمی‌کنی؟"},
		{"speaker":"vardan","left_character":"aatrin","right_character":"vardan","expression":"angry","text":"چون یک‌بار خواستم همه‌چیز را با زور برگردانم. اگر مُهرها ناگهانی بشکنند، خاطره و هویت زندگان هم از هم می‌پاشد. این را به بهای سنگینی فهمیدم."},
		{"speaker":"vardan","kind":"thought","expression":"sad","text":"اگر راه دیگری باشد... شاید هنوز دیر نشده باشد. اما اول باید ببینم نام چه کسی در این دفتر مانده است."}
	]

static func get_seal_reveal_lines(choice_path: String, clue_path: String = "ask_hidden_list") -> Array:
	var approach := "اول نام رستا را پیدا کن. باقی پاسخ‌ها بعد از آن."
	if choice_path == "inspect_tarme":
		approach = "اولین فایل سالم ترمه به اینجا اشاره می‌کرد. حالا می‌فهمم چرا."
	if clue_path == "ask_guardians":
		approach = "حلقه شکسته با هفت خط... حالا می‌دانم نشان روی سنگ‌ها متعلق به نگهبان پیشین مُهرهاست."
	return [
		{"speaker":"aatrin","kind":"thought","expression":"determined","text":approach},
		{"speaker":"vardan","left_character":"aatrin","right_character":"vardan","expression":"worried","text":"دفتر را لمس نکن. مُهر نام فقط یک فهرست نیست؛ هر اسمی که اینجا نوشته شده، به خاطره‌ای زنده در آن سوی جهان وصل است."},
		{"speaker":"aatrin","left_character":"aatrin","right_character":"vardan","expression":"determined","text":"شش سال به من گفتند خواهرم وجود نداشته. دیگر نمی‌گذارم ترس شما تصمیم بگیرد چه کسی حق دارد به یاد آورده شود."},
		{"speaker":"mahdokht","left_character":"mahdokht","right_character":"aatrin","expression":"surprised","text":"سنگ پاسخ داد... نگاه کن. نامی که از دفتر پاک شده، زیر مُهر هنوز نفس می‌کشد."},
		{"speaker":"aatrin","kind":"thought","expression":"surprised","text":"رستا... نامش اینجاست. درست زیر مُهر نام. و پایین‌تر، یک نام دیگر: یارا."},
		{"speaker":"vardan","left_character":"aatrin","right_character":"vardan","expression":"sad","text":"این نام را از کجا دیدی؟"},
		{"speaker":"aatrin","kind":"thought","expression":"determined","text":"پس خاموشی بزرگ فقط یک داستان نبود. کسی همه این نام‌ها را از جهان پاک کرده؛ و رستا هنوز آن سوی مُهر منتظر است."}
	]
