----------------------------
-- Author: Elex
-- Date: 2022-03-15 Tuesday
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
local NationalWarHonorView_ui = class("NationalWarHonorView_ui")

--#ui propertys


--#function
function NationalWarHonorView_ui:create(owner, viewType, paramTable)
	local ret = NationalWarHonorView_ui.new()
	CustomUtility:DoRes(4, true)
	CustomUtility:DoRes(520, true)
	CustomUtility:LoadUi("NationalWarHonorView.ccbi", ret, owner, true, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function NationalWarHonorView_ui:initLang()
end

function NationalWarHonorView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function NationalWarHonorView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function NationalWarHonorView_ui:onTipBtnClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onTipBtnClick", pSender, event)
end

return NationalWarHonorView_ui

