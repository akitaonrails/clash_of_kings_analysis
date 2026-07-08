----------------------------
-- Author: Elex
-- Date: 2019-07-18 Thursday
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
local KingdomTransExplainView_ui = class("KingdomTransExplainView_ui")

--#ui propertys


--#function
function KingdomTransExplainView_ui:create(owner, viewType, paramTable)
	local ret = KingdomTransExplainView_ui.new()
	CustomUtility:DoRes(0, true)
	CustomUtility:LoadUi("KingdomTransExplainView.ccbi", ret, owner, true, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function KingdomTransExplainView_ui:initLang()
	LabelSmoker:setText(self.m_titleTxt, "650228")
	LabelSmoker:setText(self.m_pLabelTTF65, "650260")
end

function KingdomTransExplainView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function KingdomTransExplainView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function KingdomTransExplainView_ui:onClickBtnFaq(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBtnFaq", pSender, event)
end

return KingdomTransExplainView_ui

