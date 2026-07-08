----------------------------
-- Author: Elex
-- Date: 2018-12-29 Saturday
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
local AllStoreSVipView_ui = class("AllStoreSVipView_ui")

--#ui propertys


--#function
function AllStoreSVipView_ui:create(owner, viewType, paramTable)
	local ret = AllStoreSVipView_ui.new()
	CustomUtility:DoRes(500, true)
	CustomUtility:DoRes(7, true)
	CustomUtility:LoadUi("AllStoreSVipView.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function AllStoreSVipView_ui:initLang()
end

function AllStoreSVipView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function AllStoreSVipView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function AllStoreSVipView_ui:onTequanBtnClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onTequanBtnClick", pSender, event)
end

function AllStoreSVipView_ui:onClickLeftBtn(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickLeftBtn", pSender, event)
end

function AllStoreSVipView_ui:onClickRightBtn(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickRightBtn", pSender, event)
end

function AllStoreSVipView_ui:onGetPointBtnClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onGetPointBtnClick", pSender, event)
end

return AllStoreSVipView_ui

