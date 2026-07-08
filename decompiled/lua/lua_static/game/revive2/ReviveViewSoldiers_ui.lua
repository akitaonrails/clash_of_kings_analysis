----------------------------
-- Author: Elex
-- Date: 2019-04-16 Tuesday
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
local ReviveViewSoldiers_ui = class("ReviveViewSoldiers_ui")

--#ui propertys


--#function
function ReviveViewSoldiers_ui:create(owner, viewType, paramTable)
	local ret = ReviveViewSoldiers_ui.new()
	CustomUtility:LoadUi("ReviveViewSoldiers.ccbi", ret, owner, true, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	if owner ~= nil and "function" == type(owner.initTableViewByOwner) then
		owner:initTableViewByOwner()
	else
		ret:initTableView()
	end
	return ret
end

function ReviveViewSoldiers_ui:initLang()
	LabelSmoker:setText(self.m_labelTitle, "550015")
	LabelSmoker:setText(self.m_label1, "550015")
	LabelSmoker:setText(self.m_label2, "550016")
	LabelSmoker:setText(self.m_label3, "550017")
	LabelSmoker:setText(self.m_pLabelTTF11, "550018")
	LabelSmoker:setText(self.m_pLabelTTFKind, "550019")
	LabelSmoker:setText(self.m_pLabelTTFNum, "550020")
	LabelSmoker:setText(self.m_labelEmpty, "562001")
end

function ReviveViewSoldiers_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function ReviveViewSoldiers_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function ReviveViewSoldiers_ui:onCloseBtnClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onCloseBtnClick", pSender, event)
end

function ReviveViewSoldiers_ui:initTableView()
	TableViewSmoker:createView(self, "m_tableView", "game.revive2.ReviveViewSoldiersCell", 1, 3, "ReviveViewSoldiersCell")
end

function ReviveViewSoldiers_ui:setTableViewDataSource(tvName, data)
	TableViewSmoker:refreshTableView(self, tvName, data)
end

return ReviveViewSoldiers_ui

