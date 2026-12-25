extends RefCounted

static func get_intro_lines() -> Array:
	return [
		{
			"speaker": "rasta",
			"left_character": "aatrin",
			"right_character": "rasta",
			"kind": "dialogue",
			"expression": "worried",
			"text": "آترین... اگر صدایم را می‌شنوی، یعنی ترمه بالاخره بیدار شده. گوش کن؛ وقت زیادی ندارم."
		},
		{
			"speaker": "aatrin",
			"left_character": "aatrin",
			"right_character": "rasta",
			"kind": "thought",
			"expression": "surprised",
			"text": "این صدا... محال است. شش سال است که هیچ‌کس حتی نام رستا را به یاد نمی‌آورد. پس چرا من هنوز صدایش را می‌شناسم؟"
		},
		{
			"speaker": "aatrin",
			"left_character": "aatrin",
			"right_character": "rasta",
			"kind": "dialogue",
			"expression": "determined",
			"text": "رستا! کجایی؟ من همه‌جا دنبالت گشتم. چرا حالا بعد از این همه سال پیام فرستادی؟"
		},
		{
			"speaker": "tarme",
			"left_character": "aatrin",
			"right_character": "tarme",
			"kind": "dialogue",
			"expression": "surprised",
			"text": "پیام ذخیره‌شده شماره هفتاد و دو. هشدار: حافظه ناقص است. مسیر آینه‌سرا در دسترس نیست."
		},
		{
			"speaker": "rasta",
			"left_character": "aatrin",
			"right_character": "rasta",
			"kind": "dialogue",
			"expression": "sad",
			"text": "به خاطراتت اعتماد نکن. مُهر نام را پیدا کن. و آترین... اگر کسی گفت مرا می‌شناسد، پیش از شنیدن حرف‌هایش خوب نگاهش کن."
		},
		{
			"speaker": "aatrin",
			"left_character": "aatrin",
			"right_character": "tarme",
			"kind": "thought",
			"expression": "determined",
			"text": "پس از آذرکوه شروع می‌کنم. این بار جواب را پیدا می‌کنم؛ حتی اگر تمام سرزمین بخواهد دوباره فراموشش کند."
		},
		{
			"speaker": "tarme",
			"kind": "choice",
			"expression": "worried",
			"text": "اتصال ناپایدار است. آخرین پاسخ آترین را ذخیره کنم؟",
			"choices": [
				{
					"text": "اول باید بدانم رستا کجاست.",
					"response": {
						"speaker": "tarme",
						"kind": "dialogue",
						"expression": "sad",
						"text": "مختصات او پاک شده‌اند؛ اما یک نشانه از آینه‌سرا باقی مانده است. دروازه زیر آذرکوه را پیدا کن."
					}
				},
				{
					"text": "اول حافظه ترمه را بررسی می‌کنم.",
					"response": {
						"speaker": "tarme",
						"kind": "dialogue",
						"expression": "surprised",
						"text": "درخواست ثبت شد. یک فایل سالم باقی مانده: «مُهر نام». مسیر آن در خرابه‌های آذرکوه آغاز می‌شود."
					}
				}
			]
		},
		{
			"speaker": "aatrin",
			"kind": "thought",
			"expression": "determined",
			"text": "آذرکوه... پس اولین سرنخ همین‌جاست. این بار اجازه نمی‌دهم حقیقت دوباره پاک شود."
		}
	]

static func get_memory_echo(memory_index: int) -> Array:
	var lines := [
		"این صدا از دل سنگ می‌آید... انگار کسی هنوز آن سوی مُهر بیدار است.",
		"اگر مُهرها از ما محافظت می‌کنند، چرا صدای زندانی‌ها را می‌شنوم؟",
		"رستا همیشه می‌گفت هیچ خاطره‌ای بی‌دلیل برنمی‌گردد. باید بفهمم این یکی چه می‌خواهد.",
		"نام یارا... چرا این اسم را می‌شناسم؟ من هرگز کسی به این نام ندیده‌ام.",
		"چراغ خاموش را به خاطر بسپار... شاید راهی هست که مجبور نباشیم چیزی را قربانی کنیم."
	]
	var index := clampi(memory_index - 1, 0, lines.size() - 1)
	return [
		{
			"speaker": "aatrin",
			"left_character": "aatrin",
			"right_character": "tarme",
			"kind": "thought",
			"expression": "worried" if index < 3 else "determined",
			"text": lines[index],
			"typing_speed": 30.0
		}
	]
