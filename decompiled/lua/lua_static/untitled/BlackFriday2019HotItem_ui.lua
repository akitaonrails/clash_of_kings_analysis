----------------------------
-- Author: Elex
-- Date: 2025-04-17 Thursday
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
local BlackFriday2019HotItem_ui = class("BlackFriday2019HotItem_ui")

--#ui propertys


--#function
function BlackFriday2019HotItem_ui:create(owner, viewType, paramTable)
	local ret = BlackFriday2019HotItem_ui.new()
	CustomUtility:DoRes(0, true)
	CustomUtility:DoRes(666, true)
	CustomUtility:LoadUi("BlackFriday2019HotItem.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function BlackFriday2019HotItem_ui:initLang()
end

function BlackFriday2019HotItem_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function BlackFriday2019HotItem_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function BlackFriday2019HotItem_ui:onBuyBtnClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onBuyBtnClick", pSender, event)
end

return BlackFriday2019HotItem_ui

