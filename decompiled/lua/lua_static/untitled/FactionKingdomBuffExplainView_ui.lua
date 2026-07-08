----------------------------
-- Author: Elex
-- Date: 2023-09-04 Monday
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
local FactionKingdomBuffExplainView_ui = class("FactionKingdomBuffExplainView_ui")

--#ui propertys


--#function
function FactionKingdomBuffExplainView_ui:create(owner, viewType, paramTable)
	local ret = FactionKingdomBuffExplainView_ui.new()
	CustomUtility:DoRes(0, true)
	CustomUtility:LoadUi("FactionKingdomBuffExplainView.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function FactionKingdomBuffExplainView_ui:initLang()
end

function FactionKingdomBuffExplainView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function FactionKingdomBuffExplainView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function FactionKingdomBuffExplainView_ui:onClickCloseBtn(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickCloseBtn", pSender, event)
end

return FactionKingdomBuffExplainView_ui

