----------------------------
-- Author: Elex
-- Date: 2020-02-06 Thursday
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
local TiandaoBoxInfoView_ui = class("TiandaoBoxInfoView_ui")

--#ui propertys


--#function
function TiandaoBoxInfoView_ui:create(owner, viewType, paramTable)
	local ret = TiandaoBoxInfoView_ui.new()
	CustomUtility:DoRes(0, true)
	CustomUtility:LoadUi("TiandaoBoxInfoView.ccbi", ret, owner, true, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function TiandaoBoxInfoView_ui:initLang()
end

function TiandaoBoxInfoView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function TiandaoBoxInfoView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function TiandaoBoxInfoView_ui:onOKButtonClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onOKButtonClick", pSender, event)
end

function TiandaoBoxInfoView_ui:onCloseButtonClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onCloseButtonClick", pSender, event)
end

function TiandaoBoxInfoView_ui:onClickBtnRateInfo(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBtnRateInfo", pSender, event)
end

return TiandaoBoxInfoView_ui

