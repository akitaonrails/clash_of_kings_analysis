----------------------------
-- Author: Elex
-- Date: 2017-03-29 21:36:09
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
local SampleSubView_ui = class("SampleSubView_ui")

--#ui propertys


--#function
function SampleSubView_ui:create(owner, viewType)
	local ret = SampleSubView_ui.new()
	CustomUtility:LoadUi("SampleSubView.ccbi", ret, owner, true, viewType)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	ret:initTableView()
	ret:initParticle()
	ret:initGroupData()
	return ret
end

function SampleSubView_ui:initLang()
end

function SampleSubView_ui:startGroup(groupId)
	GroupSmoker:startGroup(self, groupId)
end

function SampleSubView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function SampleSubView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function SampleSubView_ui:onCloseClick(pSender, event)
	ButtonSmoker:closeUi(self, pSender, event)
	ButtonSmoker:forwardFunction(self, "onCloseClick", pSender, event)
end

function SampleSubView_ui:onControlButton7(pSender, event)
	self.m_pTableView6:setTouchEnabled(true)
	ButtonSmoker:forwardFunction(self, "onControlButton7", pSender, event)
end

function SampleSubView_ui:onControlButton8(pSender, event)
	self.m_pTableView6:setTouchEnabled(false)
	ButtonSmoker:forwardFunction(self, "onControlButton8", pSender, event)
end

function SampleSubView_ui:onControlButton13(pSender, event)
	self:startGroup("1")
	ButtonSmoker:forwardFunction(self, "onControlButton13", pSender, event)
end

function SampleSubView_ui:onControlButton14(pSender, event)
	self:startGroup("2")
	ButtonSmoker:forwardFunction(self, "onControlButton14", pSender, event)
end

function SampleSubView_ui:onControlButton15(pSender, event)
	self:startGroup("3")
	ButtonSmoker:forwardFunction(self, "onControlButton15", pSender, event)
end

function SampleSubView_ui:initTableView()
	TableViewSmoker:createView(self, "m_pTableView6", "game.sample.SampleSubCell", 1, 15, "SampleSubCell")
end

function SampleSubView_ui:setTableViewDataSource(tvName, data)
	TableViewSmoker:refreshTableView(self, tvName, data)
end

function SampleSubView_ui:initParticle()
	CustomUtility:createParticle(self.m_pParticle12, "UiFireBarbecue_1", false)
end

function SampleSubView_ui:initGroupData()
	GroupSmoker:addGroupParticle(self, "m_pParticle9", {"1"}, "KingsArmy_01", true)
	GroupSmoker:addGroupParticle(self, "m_pParticle10", {"1","2"}, "bossSnow", true)
	GroupSmoker:addGroupParticle(self, "m_pParticle11", {"1","2","3"}, "Rose_1", true)
end

return SampleSubView_ui

