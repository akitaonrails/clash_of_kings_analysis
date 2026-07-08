----------------------------
-- Author: Elex
-- Date: 2021-08-09 Monday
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
local FlowerMainNode_ui = class("FlowerMainNode_ui")

--#ui propertys


--#function
function FlowerMainNode_ui:create(owner, viewType, paramTable)
	local ret = FlowerMainNode_ui.new()
	CustomUtility:DoRes(0, true)
	CustomUtility:DoRes(6, true)
	CustomUtility:DoRes(7, true)
	CustomUtility:LoadUi("FlowerMainNode.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function FlowerMainNode_ui:initLang()
	ButtonSmoker:setText(self.m_flowerBtn, "42600013")
	ButtonSmoker:setText(self.m_helpBtn, "9450289")
end

function FlowerMainNode_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function FlowerMainNode_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function FlowerMainNode_ui:onClickInfo(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickInfo", pSender, event)
end

function FlowerMainNode_ui:onClickSearch(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickSearch", pSender, event)
end

function FlowerMainNode_ui:onClickFlower(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickFlower", pSender, event)
end

function FlowerMainNode_ui:onClickHelp(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickHelp", pSender, event)
end

function FlowerMainNode_ui:onClickNo1(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickNo1", pSender, event)
end

function FlowerMainNode_ui:onClickNo2(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickNo2", pSender, event)
end

function FlowerMainNode_ui:onClickNo3(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickNo3", pSender, event)
end

function FlowerMainNode_ui:onClickShowAvatar(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickShowAvatar", pSender, event)
end

return FlowerMainNode_ui

