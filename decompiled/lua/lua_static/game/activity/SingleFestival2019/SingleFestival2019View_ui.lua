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
local SingleFestival2019View_ui = class("SingleFestival2019View_ui")

--#ui propertys


--#function
function SingleFestival2019View_ui:create(owner, viewType, paramTable)
	local ret = SingleFestival2019View_ui.new()
	CustomUtility:LoadUi("SingleFestival2019View.ccbi", ret, owner, true, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	return ret
end

function SingleFestival2019View_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function SingleFestival2019View_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function SingleFestival2019View_ui:onCleanup()
	NodeSmoker:forwardFunction(self, "onCleanup")
end


return SingleFestival2019View_ui

