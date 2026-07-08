----------------------------
-- Author: Elex
-- Date: 2021-06-04 Friday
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
local BargainKingSelectView_ui = class("BargainKingSelectView_ui")

--#ui propertys


--#function
function BargainKingSelectView_ui:create(owner, viewType, paramTable)
	local ret = BargainKingSelectView_ui.new()
	CustomUtility:LoadUi("BargainKingSelectView.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function BargainKingSelectView_ui:initLang()
end

function BargainKingSelectView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function BargainKingSelectView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function BargainKingSelectView_ui:onCloseButtonClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onCloseButtonClick", pSender, event)
end

return BargainKingSelectView_ui

