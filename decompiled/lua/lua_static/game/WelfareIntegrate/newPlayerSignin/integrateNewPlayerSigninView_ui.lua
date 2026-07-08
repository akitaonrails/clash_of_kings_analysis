----------------------------
-- Author: Elex
-- Date: 2018-12-21 Friday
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
local integrateNewPlayerSigninView_ui = class("integrateNewPlayerSigninView_ui")

--#ui propertys


--#function
function integrateNewPlayerSigninView_ui:create(owner, viewType, paramTable)
	local ret = integrateNewPlayerSigninView_ui.new()
	CustomUtility:DoRes(6, true)
	CustomUtility:DoRes(8, true)
	CustomUtility:LoadUi("integrateNewPlayerSigninView.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	if owner ~= nil and "function" == type(owner.initTableViewByOwner) then
		owner:initTableViewByOwner()
	else
		ret:initTableView()
	end
	return ret
end

function integrateNewPlayerSigninView_ui:initLang()
end

function integrateNewPlayerSigninView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function integrateNewPlayerSigninView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function integrateNewPlayerSigninView_ui:onClickTipBtn(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickTipBtn", pSender, event)
end

function integrateNewPlayerSigninView_ui:onQuestionButtonClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onQuestionButtonClick", pSender, event)
end

function integrateNewPlayerSigninView_ui:initTableView()
	TableViewSmoker:createView(self, "m_listTableView", "game.WelfareIntegrate.newPlayerSignin.integrateNewPlayerSigninCell", 1, 6, "integrateNewPlayerSigninCell")
end

function integrateNewPlayerSigninView_ui:setTableViewDataSource(tvName, data)
	TableViewSmoker:refreshTableView(self, tvName, data)
end

return integrateNewPlayerSigninView_ui

