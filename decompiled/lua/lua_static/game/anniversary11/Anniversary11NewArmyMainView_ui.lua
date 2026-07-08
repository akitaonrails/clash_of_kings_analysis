----------------------------
-- Author: Elex
-- Date: 2025-11-27 Thursday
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
local Anniversary11NewArmyMainView_ui = class("Anniversary11NewArmyMainView_ui")

--#ui propertys


--#function
function Anniversary11NewArmyMainView_ui:create(owner, viewType, paramTable)
	local ret = Anniversary11NewArmyMainView_ui.new()
	CustomUtility:DoRes(0, true)
	CustomUtility:LoadUi("Anniversary11NewArmyMainView.ccbi", ret, owner, true, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	if owner ~= nil and "function" == type(owner.initTableViewByOwner) then
		owner:initTableViewByOwner()
	else
		ret:initTableView()
	end
	return ret
end

function Anniversary11NewArmyMainView_ui:initLang()
	LabelSmoker:setText(self.m_labelTitle, "9201334")
end

function Anniversary11NewArmyMainView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function Anniversary11NewArmyMainView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function Anniversary11NewArmyMainView_ui:onClickBtnBack(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBtnBack", pSender, event)
end

function Anniversary11NewArmyMainView_ui:onControlButton17(pSender, event)
	ButtonSmoker:forwardFunction(self, "onControlButton17", pSender, event)
end

function Anniversary11NewArmyMainView_ui:initTableView()
	TableViewSmoker:createView(self, "m_headTableView", "game.anniversary11.Anniversary11NAMainCell", 0, 8, "Anniversary11NAMainCell")
end

function Anniversary11NewArmyMainView_ui:setTableViewDataSource(tvName, data)
	TableViewSmoker:refreshTableView(self, tvName, data)
end

return Anniversary11NewArmyMainView_ui

