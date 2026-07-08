----------------------------
-- Author: Elex
-- Date: 2020-08-11 Tuesday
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
local FlowerAvatarPreView_ui = class("FlowerAvatarPreView_ui")

--#ui propertys


--#function
function FlowerAvatarPreView_ui:create(owner, viewType, paramTable)
	local ret = FlowerAvatarPreView_ui.new()
	CustomUtility:DoRes(513, true)
	CustomUtility:LoadUi("FlowerAvatarPreView.ccbi", ret, owner, true, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function FlowerAvatarPreView_ui:initLang()
end

function FlowerAvatarPreView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function FlowerAvatarPreView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function FlowerAvatarPreView_ui:onClickLeft(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickLeft", pSender, event)
end

function FlowerAvatarPreView_ui:onClickRight(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickRight", pSender, event)
end

return FlowerAvatarPreView_ui

