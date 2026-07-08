----------------------------
-- Author: Elex
-- Date: 2024-06-07 Friday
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
local SkyCityOrnamentLevelInfo_ui = class("SkyCityOrnamentLevelInfo_ui")

--#ui propertys


--#function
function SkyCityOrnamentLevelInfo_ui:create(owner, viewType, paramTable)
	local ret = SkyCityOrnamentLevelInfo_ui.new()
	CustomUtility:DoRes(520, true)
	CustomUtility:DoRes(666, true)
	CustomUtility:LoadUi("SkyCityOrnamentLevelInfo.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	if owner ~= nil and "function" == type(owner.initTableViewByOwner) then
		owner:initTableViewByOwner()
	else
		ret:initTableView()
	end
	return ret
end

function SkyCityOrnamentLevelInfo_ui:initLang()
end

function SkyCityOrnamentLevelInfo_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function SkyCityOrnamentLevelInfo_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function SkyCityOrnamentLevelInfo_ui:onCloseClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onCloseClick", pSender, event)
end

function SkyCityOrnamentLevelInfo_ui:initTableView()
	TableViewSmoker:createView(self, "m_list", "game.SkyCity.Ornament.SkyCityOrnamentLevelInfoCell", 1, 20, "SkyCityOrnamentLevelInfoCell")
end

function SkyCityOrnamentLevelInfo_ui:setTableViewDataSource(tvName, data)
	TableViewSmoker:refreshTableView(self, tvName, data)
end

return SkyCityOrnamentLevelInfo_ui

