----------------------------
-- Author: Elex
-- Date: 2019-03-04 Monday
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
local KingRoadDialog_ui = class("KingRoadDialog_ui")

--#ui propertys


--#function
function KingRoadDialog_ui:create(owner, viewType, paramTable)
	local ret = KingRoadDialog_ui.new()
	CustomUtility:DoRes(11, true)
	CustomUtility:LoadUi("KingRoadDialog.ccbi", ret, owner, true, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function KingRoadDialog_ui:initLang()
	LabelSmoker:setText(self.m_labelTitle, "9700431")
	ButtonSmoker:setText(self.m_btnGoto, "164952")
end

function KingRoadDialog_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function KingRoadDialog_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function KingRoadDialog_ui:onClickBtnGoto(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBtnGoto", pSender, event)
end

return KingRoadDialog_ui

