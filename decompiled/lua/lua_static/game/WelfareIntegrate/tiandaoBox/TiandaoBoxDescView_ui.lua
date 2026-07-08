----------------------------
-- Author: Elex
-- Date: 2019-12-09 Monday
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
local TiandaoBoxDescView_ui = class("TiandaoBoxDescView_ui")

--#ui propertys


--#function
function TiandaoBoxDescView_ui:create(owner, viewType, paramTable)
	local ret = TiandaoBoxDescView_ui.new()
	CustomUtility:LoadUi("TiandaoBoxDescView.ccbi", ret, owner, true, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function TiandaoBoxDescView_ui:initLang()
end

function TiandaoBoxDescView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function TiandaoBoxDescView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function TiandaoBoxDescView_ui:onOKButtonClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onOKButtonClick", pSender, event)
end

function TiandaoBoxDescView_ui:onCloseButtonClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onCloseButtonClick", pSender, event)
end

return TiandaoBoxDescView_ui

