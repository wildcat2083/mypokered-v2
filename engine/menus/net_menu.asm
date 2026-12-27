NetworkMenu::
	xor a
	ld [wCurrentMenuItem], a
.menu
	call LoadScreenTilesFromBuffer2
	hlcoord 0, 0
	ld b, $a
	ld c, $e
	call TextBoxBorder
	call UpdateSprites
	hlcoord 2, 2
	ld de, NetMenuEntries
	call PlaceString
	ld hl, wTopMenuItemY
	ld a, 2
	ld [hli], a ; wTopMenuItemY
	dec a
	ld [hli], a ; wTopMenuItemX
	inc hl
	inc hl
	ld a, 4
	ld [hli], a ; wMaxMenuItem
	ld a, A_BUTTON | B_BUTTON
	ld [hli], a ; wMenuWatchedKeys
	xor a
	ld [hl], a
	ld hl, NetWhichText
	call PrintText
	call HandleMenuInput
	bit 1, a
	ret nz
	call PlaceUnfilledArrowMenuCursor
	ld a, [wCurrentMenuItem]
	cp 4 ; CONTROL
	jp z, NetworkControl
	push af
	xor a
	ld [wNetResult], a
	pop af
	push af
	inc a
	ld [wNetCmd], a
	ld b, 0 ; up to 256 frames, about 4 seconds
.wait
	call DelayFrame
	ld a, [wNetResult]
	and a
	jr nz, .reply
	dec b
	jr nz, .wait
	ld hl, NetNoSignalText
	jr .print
.reply
	ld hl, NetReplyText
.print
	call PrintText
	xor a
	ld [wNetCmd], a
	pop af
	ld [wCurrentMenuItem], a
	jp .menu

NetMenuEntries:
	db   "DNS"
	next "DOMAIN CTRL"
	next "SERVERS"
	next "INTERNET"
	next "CONTROL@"

NetWhichText:
	text "Check what?"
	done

NetNoSignalText:
	text "No signal from"
	line "the lab..."
	prompt

NetReplyText:
	text_ram wNetText
	text ""
	prompt

NetworkControl:
	xor a
	ld [wCurrentMenuItem], a
.menu
	call LoadScreenTilesFromBuffer2
	hlcoord 0, 0
	ld b, $8
	ld c, $e
	call TextBoxBorder
	call UpdateSprites
	hlcoord 2, 2
	ld de, NetControlEntries
	call PlaceString
	ld a, 3
	call NetSetupMenu
	ld hl, NetControlText
	call PrintText
	call HandleMenuInput
	bit 1, a
	jp nz, NetworkMenu
	call PlaceUnfilledArrowMenuCursor
	ld a, [wCurrentMenuItem]
	cp 3 ; BACK
	jp z, NetworkMenu
	push af

; confirm, with NO selected first
	xor a
	ld [wCurrentMenuItem], a
	call LoadScreenTilesFromBuffer2
	hlcoord 0, 0
	ld b, $4
	ld c, $e
	call TextBoxBorder
	call UpdateSprites
	hlcoord 2, 2
	ld de, NetConfirmEntries
	call PlaceString
	ld a, 1
	call NetSetupMenu
	ld hl, NetSureText
	call PrintText
	call HandleMenuInput
	bit 1, a
	jr nz, .cancel
	ld a, [wCurrentMenuItem]
	and a
	jr z, .cancel

	ld hl, NetWorkingText
	call PrintText
	xor a
	ld [wNetResult], a
	pop af
	push af
	add 5 ; requests 5-7 are actions
	ld [wNetCmd], a
	ld bc, 1800 ; up to 30 seconds
.wait
	call DelayFrame
	ld a, [wNetResult]
	and a
	jr nz, .reply
	dec bc
	ld a, b
	or c
	jr nz, .wait
	ld hl, NetNoSignalText
	jr .print
.reply
	ld hl, NetReplyText
.print
	call PrintText
	xor a
	ld [wNetCmd], a
.cancel
	pop af
	ld [wCurrentMenuItem], a
	jp .menu

; a = index of the last menu item
NetSetupMenu:
	ld [wMaxMenuItem], a
	ld a, 2
	ld [wTopMenuItemY], a
	dec a
	ld [wTopMenuItemX], a
	ld a, A_BUTTON | B_BUTTON
	ld [wMenuWatchedKeys], a
	xor a
	ld [wLastMenuItem], a
	ret

NetControlEntries:
	db   "PAUSE ADS"
	next "RESTART DNS"
	next "RESTART DNS2"
	next "BACK@"

NetConfirmEntries:
	db   "NO"
	next "YES@"

NetControlText:
	text "Do what?"
	done

NetSureText:
	text "Are you sure?"
	done

NetWorkingText:
	text "Working..."
	done
