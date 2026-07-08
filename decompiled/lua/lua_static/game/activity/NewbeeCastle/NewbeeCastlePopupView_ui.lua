----------------------------
-- Author: Elex
-- Date: 2017-06-01 Thursday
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
local NewbeeCastlePopupView_ui = class("NewbeeCastlePopupView_ui")

--#ui propertys


--#function
function NewbeeCastlePopupView_ui:create(owner, viewType)
	local ret = NewbeeCastlePopupView_ui.new()
	CustomUtility:DoRes(505, true)
	CustomUtility:LoadUi("NewbeeCastlePopupView.ccbi", ret, owner, true, viewType)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	if "function" == type(owner.initTableViewByOwner) then		owner:initTableViewByOwner()
	else		ret:initTableView()	end	return ret
end

function NewbeeCastlePopupView_ui:initLang()
end

function NewbeeCastlePopupView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function NewbeeCastlePopupView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function NewbeeCastlePopupView_ui:onOkBtnClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onOkBtnClick", pSender, event)
end

function NewbeeCastlePopupView_ui:initTableView()
	TableViewSmoker:createView(self, "m_pTableView8", "game.activity.NewbeeCastle.NewbeeCastlePopupCell", 1, 5, "NewbeeCastlePopupCell")
end

function NewbeeCastlePopupView_ui:setTableViewDataSource(tvName, data)
	TableViewSmoker:refreshTableView(self, tvName, data)
end

return NewbeeCastlePopupView_ui

