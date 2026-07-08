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
local BackServerActView_ui = class("BackServerActView_ui")

--#ui propertys


--#function
function BackServerActView_ui:create(owner, viewType, paramTable)
	local ret = BackServerActView_ui.new()
	CustomUtility:LoadUi("SingleFestival2019View.ccbi", ret, owner, true, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	return ret
end

function BackServerActView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function BackServerActView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function BackServerActView_ui:onCleanup()
	NodeSmoker:forwardFunction(self, "onCleanup")
end


return BackServerActView_ui