import flet as ft

from checker import FIXED, INVALID, MAX_NUMBERS, MOBILE, classify, split_numbers


def main(page: ft.Page):
    page.title = "Mynumber"
    page.rtl = True
    page.scroll = ft.ScrollMode.AUTO

    field = ft.TextField(
        label="هر شماره در یک خط (مثلاً +98...)",
        multiline=True, min_lines=6, max_lines=20,
        text_align=ft.TextAlign.LEFT,
    )
    summary = ft.Text(weight=ft.FontWeight.BOLD)
    results = ft.Column()

    def check(e):
        results.controls.clear()
        numbers = split_numbers(field.value)
        if not numbers:
            summary.value = "حداقل یک شماره وارد کنید."
        elif len(numbers) > MAX_NUMBERS:
            summary.value = f"حداکثر {MAX_NUMBERS} شماره مجاز است ({len(numbers)} وارد شده)."
        else:
            kinds = [classify(n) for n in numbers]
            summary.value = (
                f"موبایل: {kinds.count(MOBILE)} | ثابت: {kinds.count(FIXED)} | "
                f"نامعتبر: {kinds.count(INVALID)} | کل: {len(kinds)}"
            )
            for number, kind in zip(numbers, kinds):
                # Keep the number left-to-right inside the RTL layout
                results.controls.append(ft.ListTile(
                    title=ft.Text(f"\u2066{number}\u2069"), subtitle=ft.Text(kind)))
        page.update()

    page.add(ft.SafeArea(content=ft.Column(controls=[
        ft.Text("تشخیص موبایل یا ثابت", size=22, weight=ft.FontWeight.BOLD),
        field,
        ft.Button(content="بررسی", on_click=check),
        summary,
        results,
    ])))


ft.run(main)
