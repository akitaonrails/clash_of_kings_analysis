----------------------------
-- Author: Elex
-- Date: 2021-12-14 Tuesday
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
local NCPetConTractLimitView_ui = class("NCPetConTractLimitView_ui")

--#ui propertys


--#function
function NCPetConTractLimitView_ui:create(owner, viewType, paramTable)
	local ret = NCPetConTractLimitView_ui.new()
	CustomUtility:LoadUi("NCPetConTractLimitView.ccbi", ret, owner, true, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function NCPetConTractLimitView_ui:initLang()
end

function NCPetConTractLimitView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function NCPetConTractLimitView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function NCPetConTractLimitView_ui:onControlButton147(pSender, event)
	ButtonSmoker:forwardFunction(self, "onControlButton147", pSender, event)
end

function NCPetConTractLimitView_ui:onClickArrow(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickArrow", pSender, event)
end

function NCPetConTractLimitView_ui:onClickArrow(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickArrow", pSender, event)
end

return NCPetConTractLimitView_ui

