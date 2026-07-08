----------------------------
-- Author: Elex
-- Date: 2025-04-07 Monday
----------------------------

--#pre
local Drequire = Drequire
local Dprint = Dprint

local CustomUtility = Drequire("Editor.CustomUtility")
local ButtonSmoker = Drequire("Editor.ButtonSmoker")
local TableViewSmoker = Drequire("Editor.TableViewSmoker")
local LabelSmoker = Drequire("Editor.LabelSmoker")
local MarqueeSmoker = Drequire("Editor.MarqueeSmoker")
local NodeSmoker = Drequire("Editor.NodeSmoker")
local ParticleSmoker = Drequire("Editor.ParticleSmoker")
local GroupSmoker = Drequire("Editor.GroupSmoker")

--#class
local ChristmasGiftBasin_ui = class("ChristmasGiftBasin_ui")

--#ui propertys


--#function
function ChristmasGiftBasin_ui:create(owner, viewType, paramTable)
	local ret = ChristmasGiftBasin_ui.new()
	CustomUtility:DoRes(0, true)
	CustomUtility:DoRes(8, true)
	CustomUtility:LoadUi("ChristmasGiftBasin.ccbi", ret, owner, true, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function ChristmasGiftBasin_ui:initLang()
end

function ChristmasGiftBasin_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function ChristmasGiftBasin_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function ChristmasGiftBasin_ui:onPreviewClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onPreviewClick", pSender, event)
end

function ChristmasGiftBasin_ui:onTenTimeClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onTenTimeClick", pSender, event)
end

function ChristmasGiftBasin_ui:onOneTimeClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onOneTimeClick", pSender, event)
end

function ChristmasGiftBasin_ui:onClickCehckBox(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickCehckBox", pSender, event)
end

function ChristmasGiftBasin_ui:(pSender, event)
	ButtonSmoker:forwardFunction(self, "", pSender, event)
end

function ChristmasGiftBasin_ui:onClickCehckBox2(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickCehckBox2", pSender, event)
end

return ChristmasGiftBasin_ui

