-- @Author: tangwen
-- @Date:   2019-05-15 16:35:48
-- @Last Modified by:   tangwen
-- @Last Modified time: 2019-05-16 12:59:33


--#pre
local Drequire = Drequire
local Dprint = Dprint

local CustomUtility = Drequire("Editor.CustomUtility")
local ButtonSmoker = Drequire("Editor.ButtonSmoker")
-- local TableViewSmoker = Drequire("Editor.TableViewSmoker")
-- local LabelSmoker = Drequire("Editor.LabelSmoker")
-- local MarqueeSmoker = Drequire("Editor.MarqueeSmoker")
local NodeSmoker = Drequire("Editor.NodeSmoker")
-- local ParticleSmoker = Drequire("Editor.ParticleSmoker")
-- local GroupSmoker = Drequire("Editor.GroupSmoker")

--#class
local ActBossNotifyPopUp_ui = class("ActBossNotifyPopUp_ui")

--#ui propertys


--#function
function ActBossNotifyPopUp_ui:create(owner, viewType, paramTable)
	local ret = ActBossNotifyPopUp_ui.new()
	CustomUtility:LoadUi("ActBossNotify.ccbi", ret, owner, true, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function ActBossNotifyPopUp_ui:initLang()
	
end

function ActBossNotifyPopUp_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function ActBossNotifyPopUp_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function ActBossNotifyPopUp_ui:keyPressedBtnOk(pSender, event)
	ButtonSmoker:forwardFunction(self, "keyPressedBtnOk", pSender, event)
end

function ActBossNotifyPopUp_ui:onCloseClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onCloseClick", pSender, event)
end

return ActBossNotifyPopUp_ui

