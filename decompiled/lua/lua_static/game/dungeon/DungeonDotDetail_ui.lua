----------------------------
-- Author: Elex
-- Date: 2022-08-05 Friday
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
local DungeonDotDetail_ui = class("DungeonDotDetail_ui")

--#ui propertys


--#function
function DungeonDotDetail_ui:create(owner, viewType, paramTable)
	local ret = DungeonDotDetail_ui.new()
	CustomUtility:DoRes(516, true)
	CustomUtility:DoRes(0, true)
	CustomUtility:LoadUi("DungeonDotDetail.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function DungeonDotDetail_ui:initLang()
	LabelSmoker:setText(self.m_lblRwd, "52441224")
	LabelSmoker:setText(self.m_lblRwd2, "52441252")
	ButtonSmoker:setText(self.m_btnSoldier, "52441234")
	ButtonSmoker:setText(self.m_btnFight, "2000312")
	ButtonSmoker:setText(self.m_btnBack, "682655")
end

function DungeonDotDetail_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function DungeonDotDetail_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function DungeonDotDetail_ui:onClickSoldier(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickSoldier", pSender, event)
end

function DungeonDotDetail_ui:onClickFight(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickFight", pSender, event)
end

function DungeonDotDetail_ui:onClickBack(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBack", pSender, event)
end

return DungeonDotDetail_ui

