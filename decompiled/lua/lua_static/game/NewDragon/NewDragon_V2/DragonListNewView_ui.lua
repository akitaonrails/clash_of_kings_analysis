----------------------------
-- Author: Elex
-- Date: 2022-06-10 Friday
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
local DragonListNewView_ui = class("DragonListNewView_ui")

--#ui propertys


--#function
function DragonListNewView_ui:create(owner, viewType, paramTable)
	local ret = DragonListNewView_ui.new()
	CustomUtility:DoRes(0, true)
	CustomUtility:LoadUi("DragonListView_v2.ccbi", ret, owner, true, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	if owner ~= nil and "function" == type(owner.initTableViewByOwner) then
		owner:initTableViewByOwner()
	else
		ret:initTableView()
	end
	return ret
end

function DragonListNewView_ui:initLang()
end

function DragonListNewView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function DragonListNewView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function DragonListNewView_ui:onClickAllHadSkill(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickAllHadSkill", pSender, event)
end

function DragonListNewView_ui:onClickAppreciate(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickAppreciate", pSender, event)
end

function DragonListNewView_ui:onClickBag(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBag", pSender, event)
end

function DragonListNewView_ui:onClickAdvanced(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickAdvanced", pSender, event)
end

function DragonListNewView_ui:initTableView()
	TableViewSmoker:createView(self, "m_ListView", "game.NewDragon.NewDragon_V2.DragonListNewCell", 1, 5, "DragonListCell_v2")
end

function DragonListNewView_ui:setTableViewDataSource(tvName, data)
	TableViewSmoker:refreshTableView(self, tvName, data)
end

return DragonListNewView_ui

