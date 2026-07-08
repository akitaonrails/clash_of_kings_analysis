----------------------------
-- Author: Elex
-- Date: 2019-04-11 Thursday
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
local COSDonateSoldireInfoCell_ui = class("COSDonateSoldireInfoCell_ui")

--#ui propertys


--#function
function COSDonateSoldireInfoCell_ui:create(owner, viewType, paramTable)
	local ret = COSDonateSoldireInfoCell_ui.new()
	CustomUtility:LoadUi("COSDonateSoldireInfoCell.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function COSDonateSoldireInfoCell_ui:initLang()
end

function COSDonateSoldireInfoCell_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function COSDonateSoldireInfoCell_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function COSDonateSoldireInfoCell_ui:onClickInfo(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickInfo", pSender, event)
end

return COSDonateSoldireInfoCell_ui

