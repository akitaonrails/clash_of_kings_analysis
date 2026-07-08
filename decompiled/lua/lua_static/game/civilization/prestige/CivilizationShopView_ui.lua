----------------------------
-- Author: Elex
-- Date: 2020-04-02 Thursday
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
local CivilizationShopView_ui = class("CivilizationShopView_ui")

--#ui propertys


--#function
function CivilizationShopView_ui:create(owner, viewType, paramTable)
	local ret = CivilizationShopView_ui.new()
	CustomUtility:LoadUi("CivilizationShopView.ccbi", ret, owner, true, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	if owner ~= nil and "function" == type(owner.initTableViewByOwner) then
		owner:initTableViewByOwner()
	else
		ret:initTableView()
	end
	return ret
end

function CivilizationShopView_ui:initLang()
end

function CivilizationShopView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function CivilizationShopView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function CivilizationShopView_ui:onHelpButtonClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onHelpButtonClick", pSender, event)
end

function CivilizationShopView_ui:initTableView()
	TableViewSmoker:createView(self, "m_listTableView", "game.civilization.prestige.CivilizationShopCell", 1, 10, "CivilizationShopCell")
end

function CivilizationShopView_ui:setTableViewDataSource(tvName, data)
	TableViewSmoker:refreshTableView(self, tvName, data)
end

return CivilizationShopView_ui

