# Product

<!-- impeccable:product-schema 1 -->

## Platform

android

## Product Purpose

The existing Flutter app helps friends plan outings in rooms, coordinate schedules and shared costs, exchange messages, and keep personal and group photo memories. This is evidenced by docs/API_DOCS.md and the current app routes.

## Capabilities and Constraints

The requested entry flow includes native splash, an app logo, first-launch onboarding, and sign-in. The user confirmed both email/password and Google sign-in. Authentication must use the existing Let's Play REST account-session API; Supabase JWTs cannot replace those sessions. Guest room access remains part of the existing product.

## Brand Commitments

Preserve the current green palette, Be Vietnam Pro typography, and shared native widgets. The interface currently uses the working name Kèo; the project is named Let's Play. The final displayed name remains an open user choice.

## Evidence on Hand

- docs/API_DOCS.md defines account, guest, room, media, and social flows.
- app/lib/resource/styles contains the established palette and typography.
- The existing cinema logo and demo login are template assets to replace in the requested entry flow.

## Product Principles

- Explain the existing planning and photo workflows without inventing features or claims.
- Preserve guest access and a clear path to account sign-in.
- Store credentials securely and keep passwords and tokens out of logs.
- Returning signed-in users enter the app without repeating onboarding.
