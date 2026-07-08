--[[ 
    决战暗影岛:城堡血量
    @author: Awen
 ]]
local NA_CastleUI = class("NA_CastleUI", cc.Node)

function NA_CastleUI:ctor(uid)
    CCLoadSprite:call("loadDynamicResourceByName", "NightArenaUI_face")
    self.m_ctrIns = require("game.NightArena.NA_Controller").getInstance()
    self.uid = uid
    self:initSelf()
end

function NA_CastleUI:initSelf()
	local function onNodeEvent( event )
		if event == "enter" then
			self:onEnter()
	    elseif event == "exit" then
			self:onExit()
	    end
	end
	self:registerScriptHandler(onNodeEvent)
    
    self.batchNode = cc.Node:create()
    self.unBatchNode = cc.Node:create()

    local bg = CCLoadSprite:call("createScale9Sprite", "nightarena_07.png")
    bg:setAnchorPoint(ccp(0.5, 0.5))
    bg:setPreferredSize(cc.size(200, 20))
    self.batchNode:addChild(bg)

    self:refresh()
end

function NA_CastleUI:refresh(dict)
    if dict then
        local uid = tolua.cast(dict, "CCString"):getCString()
        if uid ~= self.uid then
            return
        end
    end
    
    local info = self.m_ctrIns:getPlayerInfo(self.uid)
    if info then
        if nil == self.proBar then
            if info.campAB == "1" then
                self.proBar = CCLoadSprite:call("createScale9Sprite", "nightarena_08.png")
            else
                self.proBar = CCLoadSprite:call("createScale9Sprite", "nightarena_09.png")
            end
            self.proBar:setPositionX(-98)
            self.proBar:setPreferredSize(cc.size(196, 15))
            self.proBar:setAnchorPoint(ccp(0, 0.5))
            self.batchNode:addChild(self.proBar)
        end
        if nil == self.labelProcess then
            self.labelProcess = cc.Label:createWithSystemFont("", "Helvetica", 14)
            self.labelProcess:setColor(cc.c3b(255, 255, 255))
            self.labelProcess:setHorizontalAlignment(cc.TEXT_ALIGNMENT_RIGHT)
            self.labelProcess:setAnchorPoint(ccp(1, 0.5))
            self.labelProcess:setPositionX(95)
            self.unBatchNode:addChild(self.labelProcess)
        end
    
        -- 
        local cur = atoi(info.curHp)
        local max = math.max(1, atoi(info.maxHp))
        local process = math.min(1, cur / max)
        self.proBar:setScaleX(process)
        self.labelProcess:setString(string.format("%d/%d", cur, max))

        if cur <= 0 then
            if nil == self.sprProtect then
                self.sprProtect = CCLoadSprite:createSprite("protect.png")
                self.sprProtect:setPositionY(200)
                self.batchNode:addChild(self.sprProtect)
            end
            self.sprProtect:setVisible(true)
            self.sprProtect:stopAllActions()
            local seq = cc.Sequence:create(
                cc.DelayTime:create(1.2),
                cc.FadeTo:create(0.6, 255),
                cc.DelayTime:create(0.6),
                cc.FadeTo:create(0.6, 155)
            )
            self.sprProtect:runAction(cc.RepeatForever:create(seq))
        else
            if self.sprProtect then
                self.sprProtect:stopAllActions()
                self.sprProtect:setVisible(false)
            end
        end

        if info.topPlayer == '1' then
            local topSpr = CCLoadSprite:call("createSprite", "nightarena_28.png")
            if topSpr then
                topSpr:setPosition(ccp(-130,60))
                topSpr:setScale(0.6)
                self.unBatchNode:addChild(topSpr)
            end
        end
    end
end

function NA_CastleUI:onEnter()
    registerScriptObserver(self, self.refresh, "NA_CastleUI:refresh")
end

function NA_CastleUI:onExit()
    unregisterScriptObserver(self, "NA_CastleUI:refresh")
end

return NA_CastleUI