----------------------------
-- Author: Elex
-- Date: 2024-04-23 Tuesday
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
local TheHeavensEffectView_ui = class("TheHeavensEffectView_ui")

--#ui propertys


--#function
function TheHeavensEffectView_ui:create(owner, viewType, paramTable)
	local ret = TheHeavensEffectView_ui.new()
	CustomUtility:DoRes(666, true)
	CustomUtility:LoadUi("TheHeavensEffectView.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	if owner ~= nil and "function" == type(owner.initTableViewByOwner) then
		owner:initTableViewByOwner()
	else
		ret:initTableView()
	end
	return ret
end

function TheHeavensEffectView_ui:initLang()
	LabelSmoker:setText(self.m_titleLabel, "9200629")
	LabelSmoker:setText(self.m_lblTitle1, "52027146")
	LabelSmoker:setText(self.m_lblTitle2, "9200629")
end

function TheHeavensEffectView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function TheHeavensEffectView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function TheHeavensEffectView_ui:onCloseButtonClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onCloseButtonClick", pSender, event)
end

function TheHeavensEffectView_ui:initTableView()
	TableViewSmoker:createView(self, "m_listTableView1", "game.TheHeavens.TheHeavensEffectCell", 1, 20, "TheHeavensEffectCell")
	TableViewSmoker:createView(self, "m_listTableView2", "game.TheHeavens.TheHeavensLvEffectCell", 1, 20, "TheHeavensLvEffectCell")
end

function TheHeavensEffectView_ui:setTableViewDataSource(tvName, data)
	TableViewSmoker:refreshTableView(self, tvName, data)
end

return TheHeavensEffectView_ui

