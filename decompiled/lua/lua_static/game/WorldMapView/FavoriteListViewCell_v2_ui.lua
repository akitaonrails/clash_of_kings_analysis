----------------------------
-- Author: Elex
-- Date: 2020-05-15 Friday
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
local FavoriteListViewCell_v2_ui = class("FavoriteListViewCell_v2_ui")

--#ui propertys


--#function
function FavoriteListViewCell_v2_ui:create(owner, viewType, paramTable)
	local ret = FavoriteListViewCell_v2_ui.new()
	CustomUtility:DoRes(4, true)
	CustomUtility:LoadUi("Lua_FavoriteCell_v2.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function FavoriteListViewCell_v2_ui:initLang()
end

function FavoriteListViewCell_v2_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function FavoriteListViewCell_v2_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function FavoriteListViewCell_v2_ui:onUnSelectClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onUnSelectClick", pSender, event)
end

function FavoriteListViewCell_v2_ui:onSelectClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onSelectClick", pSender, event)
end

function FavoriteListViewCell_v2_ui:onEditClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onEditClick", pSender, event)
end

function FavoriteListViewCell_v2_ui:onDelClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onDelClick", pSender, event)
end

function FavoriteListViewCell_v2_ui:onShareClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onShareClick", pSender, event)
end

return FavoriteListViewCell_v2_ui

