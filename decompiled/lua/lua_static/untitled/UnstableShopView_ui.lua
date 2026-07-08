----------------------------
-- Author: Elex
-- Date: 2025-07-21 Monday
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
local UnstableShopView_ui = class("UnstableShopView_ui")

--#ui propertys


--#function
function UnstableShopView_ui:create(owner, viewType, paramTable)
	local ret = UnstableShopView_ui.new()
	CustomUtility:DoRes(0, true)
	CustomUtility:LoadUi("UnstableShopView.ccbi", ret, owner, true, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function UnstableShopView_ui:initLang()
end

function UnstableShopView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function UnstableShopView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function UnstableShopView_ui:onClickBtnFaq(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBtnFaq", pSender, event)
end

function UnstableShopView_ui:onAddClick1(pSender, event)
	ButtonSmoker:forwardFunction(self, "onAddClick1", pSender, event)
end

function UnstableShopView_ui:onAddClick2(pSender, event)
	ButtonSmoker:forwardFunction(self, "onAddClick2", pSender, event)
end

return UnstableShopView_ui

