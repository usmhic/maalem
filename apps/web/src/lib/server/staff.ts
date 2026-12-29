/** The names typed in the four languages (`LocalizedFields`), as the API takes them. */
export const namesOf = (v: Record<string, string>) => ({
	name_fr: v.name_fr,
	name_ar: v.name_ar,
	name_en: v.name_en ?? '',
	name_es: v.name_es ?? ''
});

export const descriptionsOf = (v: Record<string, string>) => ({
	description_fr: v.description_fr ?? '',
	description_ar: v.description_ar ?? '',
	description_en: v.description_en ?? '',
	description_es: v.description_es ?? ''
});
