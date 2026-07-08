----------------------------
-- Author: Elex
-- Date: 2024-03-20 Wednesday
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
local SkyCityOrnamentCell_ui = class("SkyCityOrnamentCell_ui")

--#ui propertys


--#function
function SkyCityOrnamentCell_ui:create(owner, viewType, paramTable)
	local ret = SkyCityOrnamentCell_ui.new()
	CustomUtility:DoRes(666, true)
	CustomUtility:DoRes(0, true)
	CustomUtility:LoadUi("SkyCityOrnamentCell.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function SkyCityOrnamentCell_ui:initLang()
end

function SkyCityOrnamentCell_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function SkyCityOrnamentCell_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function SkyCityOrnamentCell_ui:onClickInfoBtnClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickInfoBtnClick", pSender, event)
end

function SkyCityOrnamentCell_ui:onClickUseBtnClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickUseBtnClick", pSender, event)
end

return SkyCityOrnamentCell_ui

