----------------------------
-- Author: Elex
-- Date: 2025-03-14 Friday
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
local DoubleDragonGarrisonView_ui = class("DoubleDragonGarrisonView_ui")

--#ui propertys


--#function
function DoubleDragonGarrisonView_ui:create(owner, viewType, paramTable)
	local ret = DoubleDragonGarrisonView_ui.new()
	CustomUtility:DoRes(666, true)
	CustomUtility:LoadUi("DoubleDragonGarrisonView.ccbi", ret, owner, true, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	if owner ~= nil and "function" == type(owner.initTableViewByOwner) then
		owner:initTableViewByOwner()
	else
		ret:initTableView()
	end
	return ret
end

function DoubleDragonGarrisonView_ui:initLang()
end

function DoubleDragonGarrisonView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function DoubleDragonGarrisonView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function DoubleDragonGarrisonView_ui:onBackBtn(pSender, event)
	ButtonSmoker:forwardFunction(self, "onBackBtn", pSender, event)
end

function DoubleDragonGarrisonView_ui:onCancelActiveClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onCancelActiveClick", pSender, event)
end

function DoubleDragonGarrisonView_ui:onCancelActiveBuildClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onCancelActiveBuildClick", pSender, event)
end

function DoubleDragonGarrisonView_ui:onFaqClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onFaqClick", pSender, event)
end

function DoubleDragonGarrisonView_ui:onBackCommon(pSender, event)
	ButtonSmoker:forwardFunction(self, "onBackCommon", pSender, event)
end

function DoubleDragonGarrisonView_ui:initTableView()
	TableViewSmoker:createView(self, "m_ListView", "game.NewDragon.NewDragon_V2.DoubleDragonGarrisonCell", 1, 5, "DoubleDragonGarrisonCell")
end

function DoubleDragonGarrisonView_ui:setTableViewDataSource(tvName, data)
	TableViewSmoker:refreshTableView(self, tvName, data)
end

return DoubleDragonGarrisonView_ui

