-- 小黄书cell
local DragonStatisticsCellLua = class('DragonStatisticsCellLua', cc.Layer)


local CampType = {-- -1中立, 0红, 1蓝 
    NONE = "-1",        --没有选择任何阵营
    RED  = "0",         --阵营红 
    BLUE = "1",         --阵营蓝 
}

function DragonStatisticsCellLua:create(info, clickArea)
    local view = DragonStatisticsCellLua.new()
    Drequire("game.dragonBattle.S11.DragonStatisticsCellLua_ui"):create(view, 0)
    if view:initView(info, clickArea) then
        return view
    end
end

function DragonStatisticsCellLua:initView(info, clickArea)
    local function onTouch(eventType, x, y)  
        if eventType == "began" then  
            return self:onTouchBegan(x, y)  
        elseif eventType == "moved" then  
            return self:onTouchMoved(x, y)  
        else  
            return self:onTouchEnded(x, y)  
        end
    end
    self.ui.m_touchLayer:setTouchEnabled(true)
    self.ui.m_touchLayer:registerScriptTouchHandler(onTouch)
    self.ui.m_touchLayer:setSwallowsTouches(false)

    self:setData(info,clickArea)
    return true
end

function DragonStatisticsCellLua:setData(m_info, clickArea)
    self.m_cellInfo = m_info
    self.m_clickArea = clickArea
    if not m_info then return end

    local playerName = ""
    local abbr = m_info.abbr
    if abbr and abbr ~= "" then
        playerName = "(".. abbr ..")"
    end
    playerName = playerName .. m_info.name
    if string.len(playerName)>15 then
        playerName = CCCommonUtilsForLua:call("subStrByUtf8",playerName,0,14)
        playerName = playerName .. "..."
    end
    self.ui.m_allianceName:setString(playerName)

    local scoreStr = _lang("140096") .. ":"..m_info.score
    self.ui.m_scoreTxt:setString(scoreStr)

    self.ui.m_numTxt:setString("X " .. m_info.awardNum)
    local winTxtStr = _lang("140055") .. ":" .. m_info.winNum
    self.ui.m_winTxt:setString(winTxtStr)
    local failTxtStr = _lang("140056") .. ":" .. m_info.failNum
    self.ui.m_failTxt:setString(failTxtStr)
    local killTxtStr = _lang("140057") .. ":" .. m_info.killNum
    self.ui.m_killTxt:setString(killTxtStr)
    local bNumTxtStr = _lang("140058") .. ":" .. m_info.holdNum
    local serverType = GlobalData:call("shared"):getProperty("serverType")
    if serverType ~= ServerType.SERVER_DRAGON_BATTLE_TERRITORIAL_WAR then --巨龙领土战不显示占领数
        self.ui.m_bNumTxt:setString(bNumTxtStr)
    end

    local flag = m_info.flag
    if string.isNilOrEmpty(flag) or flag=="0" then
        self.ui.m_openNode:setVisible(false)
        self.ui.m_normalNode:setPositionY(0)
        self.ui.m_arrow:setRotation(270)
    else
        self.ui.m_openNode:setVisible(true)
        self.ui.m_normalNode:setPositionY(50)
        self.ui.m_arrow:setRotation(0)
    end
    local camp = m_info.campType --0 红 、1 蓝
    local playerInfo = GlobalData:call("shared"):getProperty("playerInfo")
    if m_info.id==playerInfo:getProperty("uid") then
        self.ui.m_allianceName:setColor(cc.c3b(255,234,64))
        self.ui.m_scoreTxt:setColor(cc.c3b(255,234,64))
    else
        self.ui.m_allianceName:setColor(cc.c3b(212,198,161))
        self.ui.m_scoreTxt:setColor(cc.c3b(212,198,161))
    end
    if self.ui.m_enemySign then
        local pic = camp==CampType.RED and "dragon_cell_bg2.png" or "dragon_cell_bg1.png"
        local sf = CCLoadSprite:call("getSF", pic) 
        if sf then
            self.ui.m_enemySign:initWithSpriteFrame(sf)
            self.ui.m_enemySign:setContentSize(CCSize(640,68))
        end
    end
end

function DragonStatisticsCellLua:onTouchBegan(x, y)
    if isTouchInside(self.ui.m_touchLayer, x, y) then
        self.startPoint = ccp(x, y)
        return true
    end
    return false
end

function DragonStatisticsCellLua:onTouchMoved(x, y)
end

function DragonStatisticsCellLua:onTouchEnded(x, y)
    if not self.startPoint then return end
    if ccpDistance(self.startPoint, ccp(x, y)) > 10 then return end
    if isTouchInside(self.ui.m_touchLayer, x, y) and isTouchInside(self.m_clickArea, x, y) then
		if string.isNilOrEmpty(self.m_cellInfo.flag) or self.m_cellInfo.flag == "0" then
            self.ui.m_arrow:setRotation(0)
            self.m_cellInfo.flag = "1"
        else
            self.ui.m_arrow:setRotation(270)
            self.m_cellInfo.flag = "0"
        end
        CCSafeNotificationCenter:postNotification("DRAGON_STATISTICS_CELL_CLICK")
	end
end

return DragonStatisticsCellLua