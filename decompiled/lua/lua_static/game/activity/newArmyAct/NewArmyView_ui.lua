----------------------------
-- Author: Elex
-- Date: 2025-04-09 Wednesday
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
local NewArmyView_ui = class("NewArmyView_ui")

--#ui propertys


--#function
function NewArmyView_ui:create(owner, viewType, paramTable)
	local ret = NewArmyView_ui.new()
	CustomUtility:DoRes(209, true)
	CustomUtility:DoRes(0, true)
	CustomUtility:LoadUi("NewArmyView.ccbi", ret, owner, true, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	if owner ~= nil and "function" == type(owner.initTableViewByOwner) then
		owner:initTableViewByOwner()
	else
		ret:initTableView()
	end
	return ret
end

function NewArmyView_ui:initLang()
	LabelSmoker:setText(self.m_lbFree, "50030102")
	LabelSmoker:setText(self.m_lb1, "50030106")
	ButtonSmoker:setText(self.m_btn2, "50030108")
	ButtonSmoker:setText(self.m_btn1, "50030107")
end

function NewArmyView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function NewArmyView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function NewArmyView_ui:onClickHelp(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickHelp", pSender, event)
end

function NewArmyView_ui:onFreeBoxBtn(pSender, event)
	ButtonSmoker:forwardFunction(self, "onFreeBoxBtn", pSender, event)
end

function NewArmyView_ui:onClickBtn(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBtn", pSender, event)
end

function NewArmyView_ui:onClickBtn(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBtn", pSender, event)
end

function NewArmyView_ui:onClickBtnTip(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBtnTip", pSender, event)
end

function NewArmyView_ui:initTableView()
	TableViewSmoker:createView(self, "m_nodeTV", "game.activity.newArmyAct.NewArmyCell", 1, 3, "newArmyCell")
end

function NewArmyView_ui:setTableViewDataSource(tvName, data)
	TableViewSmoker:refreshTableView(self, tvName, data)
end

return NewArmyView_ui

