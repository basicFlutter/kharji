# Cursor — Foveo

تنظیمات AI این پروژه: **Rules** (خودکار) و **Skills** (با `@mention`).

📖 **راهنمای کامل:** [docs/cursor-workflow-guide.md](../docs/cursor-workflow-guide.md)

## شروع سریع

**Feature جدید** — فقط یک skill در یک پیام:

```
@flutter-feature-workflow
Feature جدید: [توضیح]
```

بعداً، در زمان مناسب:

```
@code-reviewer        ← بعد از اتمام کد
@release-manager      ← قبل از merge
```

**در صورت بروز باگ:** `@debugger` + شرح مشکل (ریشه‌یابی قبل از هر اصلاح).

**طراحی UI/UX:** ابزار `ui-ux-pro-max` برای پالت/فونت/استایل/UX (خودکار یا با اجرای `python .cursor/skills/ui-ux-pro-max/scripts/search.py`).

> هر چند skill را با هم در یک پیام ننویسید. جزئیات: [راهنما → یک skill در هر پیام](../docs/cursor-workflow-guide.md#یک-skill-در-هر-پیام)

## مسیرها

| نوع | مسیر |
|-----|------|
| Rules | `.cursor/rules/` |
| Skills | `.cursor/skills/` |
| Docs | `docs/` |
