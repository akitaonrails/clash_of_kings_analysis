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
local NaFuCongra_ui = class("NaFuCongra_ui")

--#ui propertys


--#function
function NaFuCongra_ui:create(owner, viewType, paramTable)
	local ret = NaFuCongra_ui.new()
	CustomUtility:LoadUi("NaFuCongra.ccbi", ret, owner, true, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	return ret
end

function NaFuCongra_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function NaFuCongra_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function NaFuCongra_ui:onCleanup()
	NodeSmoker:forwardFunction(self, "onCleanup")
end

function NaFuCongra_ui:onTenTimeClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onTenTimeClick", pSender, event)
end

function NaFuCongra_ui:onOneTimeClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onOneTimeClick", pSender, event)
end

return NaFuCongra_ui

