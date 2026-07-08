----------------------------
-- Author: Elex
-- Date: 2018-05-21 Monday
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
local PveHeroSelectView_ui = class("PveHeroSelectView_ui")

--#ui propertys


--#function
function PveHeroSelectView_ui:create(owner, viewType, paramTable)
	local ret = PveHeroSelectView_ui.new()
	CustomUtility:LoadUi("HeroPveHeroSelectView.ccbi", ret, owner, true, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	if owner ~= nil and "function" == type(owner.initTableViewByOwner) then
		owner:initTableViewByOwner()
	else
		ret:initTableView()
	end
	return ret
end

function PveHeroSelectView_ui:initLang()
end

function PveHeroSelectView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function PveHeroSelectView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function PveHeroSelectView_ui:onHelpButtonClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onHelpButtonClick", pSender, event)
end

function PveHeroSelectView_ui:onBackClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onBackClick", pSender, event)
end

function PveHeroSelectView_ui:onControlButton55(pSender, event)
	ButtonSmoker:forwardFunction(self, "onControlButton55", pSender, event)
end

function PveHeroSelectView_ui:onControlButton56(pSender, event)
	ButtonSmoker:forwardFunction(self, "onControlButton56", pSender, event)
end

function PveHeroSelectView_ui:onOkButtonClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onOkButtonClick", pSender, event)
end

function PveHeroSelectView_ui:initTableView()
	TableViewSmoker:createView(self, "m_listTableView1", "game.Training.PveHeroSelectCell_2", 0, 3, "PveHeroSelectCell_2")
end

function PveHeroSelectView_ui:setTableViewDataSource(tvName, data)
	TableViewSmoker:refreshTableView(self, tvName, data)
end

return PveHeroSelectView_ui

