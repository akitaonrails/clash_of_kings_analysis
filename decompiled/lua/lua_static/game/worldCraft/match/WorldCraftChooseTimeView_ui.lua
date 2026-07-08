----------------------------
-- Author: Elex
-- Date: 2021-04-12 Monday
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
local WorldCraftChooseTimeView_ui = class("WorldCraftChooseTimeView_ui")

--#ui propertys


--#function
function WorldCraftChooseTimeView_ui:create(owner, viewType, paramTable)
	local ret = WorldCraftChooseTimeView_ui.new()
	CustomUtility:LoadUi("WorldCraftChooseTimeView.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	if owner ~= nil and "function" == type(owner.initTableViewByOwner) then
		owner:initTableViewByOwner()
	else
		ret:initTableView()
	end
	return ret
end

function WorldCraftChooseTimeView_ui:initLang()
	LabelSmoker:setText(self.m_titleLabel1, "140274")
	LabelSmoker:setText(self.m_titleLabel2, "140361")
	ButtonSmoker:setText(self.m_btnConfirm, "101274")
end

function WorldCraftChooseTimeView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function WorldCraftChooseTimeView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function WorldCraftChooseTimeView_ui:onCloseButtonClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onCloseButtonClick", pSender, event)
end

function WorldCraftChooseTimeView_ui:onClickConfirm(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickConfirm", pSender, event)
end

function WorldCraftChooseTimeView_ui:initTableView()
	TableViewSmoker:createView(self, "m_listTableView", "game.worldCraft.match.WorldCraftChooseTimeCell", 1, 5, "WorldCraftChooseTimeCell")
end

function WorldCraftChooseTimeView_ui:setTableViewDataSource(tvName, data)
	TableViewSmoker:refreshTableView(self, tvName, data)
end

return WorldCraftChooseTimeView_ui

