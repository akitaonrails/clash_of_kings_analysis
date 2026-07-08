----------------------------
-- Author: Elex
-- Date: 2021-02-02 Tuesday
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
local AncestralMonsterIntro_ui = class("AncestralMonsterIntro_ui")

--#ui propertys


--#function
function AncestralMonsterIntro_ui:create(owner, viewType, paramTable)
	local ret = AncestralMonsterIntro_ui.new()
	CustomUtility:DoRes(100, true)
	CustomUtility:LoadUi("AncestralMonsterIntro.ccbi", ret, owner, true, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	if owner ~= nil and "function" == type(owner.initTableViewByOwner) then
		owner:initTableViewByOwner()
	else
		ret:initTableView()
	end
	return ret
end

function AncestralMonsterIntro_ui:initLang()
end

function AncestralMonsterIntro_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function AncestralMonsterIntro_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function AncestralMonsterIntro_ui:onClickBtn(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBtn", pSender, event)
end

function AncestralMonsterIntro_ui:initTableView()
	TableViewSmoker:createView(self, "m_listView", "game.Battlefield.AncestralMonsterCell", 1, 4, "AncestralMonsterCell")
end

function AncestralMonsterIntro_ui:setTableViewDataSource(tvName, data)
	TableViewSmoker:refreshTableView(self, tvName, data)
end

return AncestralMonsterIntro_ui

