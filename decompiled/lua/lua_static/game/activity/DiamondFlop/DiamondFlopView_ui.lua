----------------------------
-- Author: Elex
-- Date: 2021-05-07 Friday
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
local DiamondFlopView_ui = class("DiamondFlopView_ui")

--#ui propertys


--#function
function DiamondFlopView_ui:create(owner, viewType, paramTable)
	local ret = DiamondFlopView_ui.new()
	CustomUtility:LoadUi("DiamondFlopView.ccbi", ret, owner, true, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	if owner ~= nil and "function" == type(owner.initTableViewByOwner) then
		owner:initTableViewByOwner()
	else
		ret:initTableView()
	end
	return ret
end

function DiamondFlopView_ui:initLang()
	LabelSmoker:setText(self.m_lb5, "9711906")
	LabelSmoker:setText(self.m_lb2, "52132122")
	ButtonSmoker:setText(self.m_btnChange, "52132124")
	ButtonSmoker:setText(self.m_btnReset, "52132125")
	ButtonSmoker:setText(self.m_btnOneClick, "9200698")
	MarqueeSmoker:setText(self.m_lb1, "52132123")
end

function DiamondFlopView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function DiamondFlopView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function DiamondFlopView_ui:onClickBtnChange(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBtnChange", pSender, event)
end

function DiamondFlopView_ui:onClickBtnReset(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBtnReset", pSender, event)
end

function DiamondFlopView_ui:onClickBtnOneClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBtnOneClick", pSender, event)
end

function DiamondFlopView_ui:initTableView()
	TableViewSmoker:createView(self, "m_listTableView", "game.activity.DiamondFlop.DiamondFlopItemCell", 0, 10, "DiamondFlopItemCell")
end

function DiamondFlopView_ui:setTableViewDataSource(tvName, data)
	TableViewSmoker:refreshTableView(self, tvName, data)
end

return DiamondFlopView_ui

