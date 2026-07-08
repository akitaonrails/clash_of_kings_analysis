----------------------------
-- Author: Elex
-- Date: 2022-12-28 Wednesday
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
local GiveLikeList_ui = class("GiveLikeList_ui")

--#ui propertys


--#function
function GiveLikeList_ui:create(owner, viewType, paramTable)
	local ret = GiveLikeList_ui.new()
	CustomUtility:DoRes(0, true)
	CustomUtility:LoadUi("GiveLikeList.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	if owner ~= nil and "function" == type(owner.initTableViewByOwner) then
		owner:initTableViewByOwner()
	else
		ret:initTableView()
	end
	return ret
end

function GiveLikeList_ui:initLang()
end

function GiveLikeList_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function GiveLikeList_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function GiveLikeList_ui:onClickTips(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickTips", pSender, event)
end

function GiveLikeList_ui:initTableView()
	TableViewSmoker:createView(self, "m_listTableView", "game.NewWorld.like.GiveLikeCell", 1, 20, "GiveLikeCell")
end

function GiveLikeList_ui:setTableViewDataSource(tvName, data)
	TableViewSmoker:refreshTableView(self, tvName, data)
end

return GiveLikeList_ui

