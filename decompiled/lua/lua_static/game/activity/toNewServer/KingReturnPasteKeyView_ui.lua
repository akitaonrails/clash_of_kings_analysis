----------------------------
-- Author: Elex
-- Date: 2018-03-02 Friday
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
local KingReturnPasteKeyView_ui = class("KingReturnPasteKeyView_ui")

--#ui propertys


--#function
function KingReturnPasteKeyView_ui:create(owner, viewType)
	local ret = KingReturnPasteKeyView_ui.new()
	CustomUtility:LoadUi("KingReturnPasteKeyView.ccbi", ret, owner, true, viewType)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function KingReturnPasteKeyView_ui:initLang()
end

function KingReturnPasteKeyView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function KingReturnPasteKeyView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function KingReturnPasteKeyView_ui:onPasteBtnClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onPasteBtnClick", pSender, event)
end

function KingReturnPasteKeyView_ui:onOkBtnClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onOkBtnClick", pSender, event)
end

function KingReturnPasteKeyView_ui:onClickCloseBtn(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickCloseBtn", pSender, event)
end

return KingReturnPasteKeyView_ui

