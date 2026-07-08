----------------------------
-- Author: Elex
-- Date: 2018-11-08 Thursday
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
local OneKeyBuffRename_ui = class("OneKeyBuffRename_ui")

--#ui propertys


--#function
function OneKeyBuffRename_ui:create(owner, viewType, paramTable)
	local ret = OneKeyBuffRename_ui.new()
	CustomUtility:LoadUi("OneKeyBuffRename.ccbi", ret, owner, true, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function OneKeyBuffRename_ui:initLang()
end

function OneKeyBuffRename_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function OneKeyBuffRename_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function OneKeyBuffRename_ui:onOkBtnClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onOkBtnClick", pSender, event)
end

function OneKeyBuffRename_ui:onNoBtnClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onNoBtnClick", pSender, event)
end

return OneKeyBuffRename_ui

