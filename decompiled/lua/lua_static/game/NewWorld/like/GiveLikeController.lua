-- 纷争点赞控制类
local GiveLikeController = class("GiveLikeController")
local _GiveLikeController_ = _GiveLikeController_ or nil

function GiveLikeController.getInstance()
    if not _GiveLikeController_ then
        _GiveLikeController_ = GiveLikeController.new()
		guiCommonGlobal.controllerAutoPurge(_GiveLikeController_)
    end
    return _GiveLikeController_
end

function GiveLikeController:ctor()
    
	self.faction_givelike_main = "faction_givelike_main"
	self.faction_givelike_history = "faction_givelike_history"
    self.faction_givelike_fabulous = "faction_givelike_fabulous"
end

---------------------Strat  clashKingdom.power.king.main     纷争之主main
function GiveLikeController:reqPresentMain()  
	local cmd = 'clashKingdom.power.king.main'
	local params = nil
	utils.requestServer( cmd, params, nil, function ( tbl )
		self:parsePresentMain(tbl)
	end )
end

function GiveLikeController:parsePresentMain(tbl)
    if tbl and tbl.powerKing then
        self.m_presentMain = tbl
    else
        self.m_presentMain = {count = 0, kingName=require("game.NewWorld.FactionController").getInstance().factionNum,kingHeadIcon="g044"}
    end
	gNotifierCenter:trigger(self.faction_givelike_main)
end

function GiveLikeController:getPresentMain()
	return self.m_presentMain or {}
end

---------------------Strat  clashKingdom.power.king.history     纷争之主history
function GiveLikeController:reqPresentHistory()  
	local cmd = 'clashKingdom.power.king.history'
	local params = nil
	utils.requestServer( cmd, params, nil, function ( tbl )
		self:parsePresentHistory(tbl)
	end )
end

function GiveLikeController:parsePresentHistory(tbl)
    if tbl and tbl.powerKings and #tbl.powerKings > 0 then
        self.m_presentHistory = tbl
        gNotifierCenter:trigger(self.faction_givelike_history)
    end
end

function GiveLikeController:getPresentHistory()
	return self.m_presentHistory or {}
end

---------------------Strat  clashKingdom.fabulous     纷争之主点赞
function GiveLikeController:reqPresentFabulous()  
	local cmd = 'clashKingdom.fabulous'
	local params = {{"targetId",CCString:create(self.m_presentMain.powerKing.uid)}}
	utils.requestServer( cmd, params, nil, function ( tbl )
		self:parsePresentFabulous(tbl)
	end )
end

function GiveLikeController:parsePresentFabulous(tbl)
    if tbl and tbl.count then
        self.m_presentFabulous = tbl
        gNotifierCenter:trigger(self.faction_givelike_fabulous)
    end
end

function GiveLikeController:getPresentFabulous()
	return self.m_presentFabulous or {}
end

return GiveLikeController