----------------------------
-- Author: Elex
-- Date: 2018-08-28 Tuesday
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
local VipStoreUpgradeView_ui = class("VipStoreUpgradeView_ui")

--#ui propertys


--#function
function VipStoreUpgradeView_ui:create(owner, viewType, paramTable)
	local ret = VipStoreUpgradeView_ui.new()
	CustomUtility:DoRes(11, true)
	CustomUtility:DoRes(505, true)
	CustomUtility:LoadUi("Lua_VipStoreUpgradeView.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function VipStoreUpgradeView_ui:initLang()
end

function VipStoreUpgradeView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function VipStoreUpgradeView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function VipStoreUpgradeView_ui:onConfirmBtnClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onConfirmBtnClick", pSender, event)
end

return VipStoreUpgradeView_ui

