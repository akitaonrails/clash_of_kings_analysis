----------------------------
-- Author: Elex
-- Date: 2019-06-27 Thursday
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
local NationalWarKingGiftView_ui = class("NationalWarKingGiftView_ui")

--#ui propertys


--#function
function NationalWarKingGiftView_ui:create(owner, viewType, paramTable)
	local ret = NationalWarKingGiftView_ui.new()
	CustomUtility:LoadUi("NationalWarKingGiftView.ccbi", ret, owner, true, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function NationalWarKingGiftView_ui:initLang()
end

function NationalWarKingGiftView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function NationalWarKingGiftView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function NationalWarKingGiftView_ui:onClickHead(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickHead", pSender, event)
end

function NationalWarKingGiftView_ui:onTipBtnClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onTipBtnClick", pSender, event)
end

return NationalWarKingGiftView_ui

