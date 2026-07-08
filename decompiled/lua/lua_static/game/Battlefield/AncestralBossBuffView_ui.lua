----------------------------
-- Author: Elex
-- Date: 2019-01-04 Friday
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
local AncestralBossBuffView_ui = class("AncestralBossBuffView_ui")

--#ui propertys


--#function
function AncestralBossBuffView_ui:create(owner, viewType, paramTable)
	local ret = AncestralBossBuffView_ui.new()
	CustomUtility:LoadUi("BattlefieldAncestralBossBuffView.ccbi", ret, owner, true, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	if owner ~= nil and "function" == type(owner.initTableViewByOwner) then
		owner:initTableViewByOwner()
	else
		ret:initTableView()
	end
	return ret
end

function AncestralBossBuffView_ui:initLang()
end

function AncestralBossBuffView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function AncestralBossBuffView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function AncestralBossBuffView_ui:onCloseButtonClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onCloseButtonClick", pSender, event)
end

function AncestralBossBuffView_ui:initTableView()
	TableViewSmoker:createView(self, "m_listView", "game.Battlefield.AncestralBossBuffCell", 1, 2, "BattlefieldAncestralBossBuffCell")
end

function AncestralBossBuffView_ui:setTableViewDataSource(tvName, data)
	TableViewSmoker:refreshTableView(self, tvName, data)
end

return AncestralBossBuffView_ui

