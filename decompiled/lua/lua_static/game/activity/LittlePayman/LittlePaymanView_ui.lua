-- @Author: tangwen
-- @Date:   2019-06-03 15:59:06
-- @Last Modified by:   tangwen
-- @Last Modified time: 2019-06-18 11:59:11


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
local LittlePaymanView_ui = class("LittlePaymanView_ui")

--#ui propertys


--#function
function LittlePaymanView_ui:create(owner, viewType, paramTable)
	local ret = LittlePaymanView_ui.new()
	CustomUtility:LoadUi("LittlePaymanView.ccbi", ret, owner, true, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	return ret
end

function LittlePaymanView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function LittlePaymanView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function LittlePaymanView_ui:onCleanup()
	NodeSmoker:forwardFunction(self, "onCleanup")
end

function LittlePaymanView_ui:onFolderClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onFolderClick", pSender, event)
end

function LittlePaymanView_ui:onChargeClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onChargeClick", pSender, event)
end

function LittlePaymanView_ui:onClickBtnTip(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBtnTip", pSender, event)
end

return LittlePaymanView_ui

