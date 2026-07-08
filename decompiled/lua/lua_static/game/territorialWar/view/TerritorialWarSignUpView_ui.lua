----------------------------
-- Author: Elex
-- Date: 2023-05-15 Monday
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
local TerritorialWarSignUpView_ui = class("TerritorialWarSignUpView_ui")

--#ui propertys


--#function
function TerritorialWarSignUpView_ui:create(owner, viewType, paramTable)
	local ret = TerritorialWarSignUpView_ui.new()
	CustomUtility:DoRes(0, true)
	CustomUtility:LoadUi("TerritorialWarSignUpView.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	if owner ~= nil and "function" == type(owner.initTableViewByOwner) then
		owner:initTableViewByOwner()
	else
		ret:initTableView()
	end
	return ret
end

function TerritorialWarSignUpView_ui:initLang()
	LabelSmoker:setText(self.m_labelTitle, "52525340")
end

function TerritorialWarSignUpView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function TerritorialWarSignUpView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function TerritorialWarSignUpView_ui:onCloseButtonClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onCloseButtonClick", pSender, event)
end

function TerritorialWarSignUpView_ui:onButtonClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onButtonClick", pSender, event)
end

function TerritorialWarSignUpView_ui:initTableView()
	TableViewSmoker:createView(self, "m_timeList", "game.territorialWar.view.TerritorialWarSignUpCell", 1, 6, "TerritorialWarSignUpCell")
end

function TerritorialWarSignUpView_ui:setTableViewDataSource(tvName, data)
	TableViewSmoker:refreshTableView(self, tvName, data)
end

return TerritorialWarSignUpView_ui

