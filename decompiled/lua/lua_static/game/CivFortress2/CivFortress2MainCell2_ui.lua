----------------------------
-- Author: Elex
-- Date: 2019-04-30 Tuesday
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
local CivFortress2MainCell2_ui = class("CivFortress2MainCell2_ui")

--#ui propertys


--#function
function CivFortress2MainCell2_ui:create(owner, viewType, paramTable)
	local ret = CivFortress2MainCell2_ui.new()
	CustomUtility:DoRes(0, true)
	CustomUtility:LoadUi("CivFortress2MainCell2.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function CivFortress2MainCell2_ui:initLang()
end

function CivFortress2MainCell2_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function CivFortress2MainCell2_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function CivFortress2MainCell2_ui:onClickBtnFree(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBtnFree", pSender, event)
end

function CivFortress2MainCell2_ui:onClickBtnGather(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBtnGather", pSender, event)
end

function CivFortress2MainCell2_ui:onBtn1Click(pSender, event)
	ButtonSmoker:forwardFunction(self, "onBtn1Click", pSender, event)
end

function CivFortress2MainCell2_ui:onBtn2Click(pSender, event)
	ButtonSmoker:forwardFunction(self, "onBtn2Click", pSender, event)
end

function CivFortress2MainCell2_ui:onBtn3Click(pSender, event)
	ButtonSmoker:forwardFunction(self, "onBtn3Click", pSender, event)
end

return CivFortress2MainCell2_ui

