-- 巨龙排行 cell
local DragonBattleS8RankCell = class("DragonBattleS8RankCell",
    function()
        return cc.Layer:create()
    end
)
DragonBattleS8RankCell.__index = DragonBattleS8RankCell
local RANKTYPE = {
    ALL = 0, -- 0:巨龙榜总榜
    TOP = 1, -- 1:巨龙榜（前64名）
    BEHIND = 2, -- 2:巨龙榜荣耀（64名后）
    NORMAL = 3 -- 3:普通荣耀榜
}

function DragonBattleS8RankCell:create(data)
    local ret = DragonBattleS8RankCell.new()
	Drequire("game.dragonBattle.S8.DragonBattleS8RankCell_ui"):create(ret)
	if ret:initView(data) then
		return ret
    end
    return nil
end

function DragonBattleS8RankCell:initView(data)
    self.dbs8Ctrl = require("game.dragonBattle.S8.DragonBattleS8Controller").getInstance()
    registerTouchHandler(self)
    self:setTouchEnabled(true)
    self:setSwallowsTouches(false)

    -- self:refreshCell(data)
    return true
end

function DragonBattleS8RankCell:refreshCell(data, idx, tabType)
    -- dump(data, "DragonBattleS8RankCell:refreshCell", 10)
    self.data = data
    self.idx = idx
    self.showType = data.showType
    self.hasShow = data.hasShow
    self.view = data.view

    self.ui.m_rankNode:setVisible(self.showType == 0)
    self.ui.m_topNode:setVisible(self.showType == 1 or self.showType == 2)
    self.ui.m_sprPower:setVisible(false)
    self.ui.m_powerTxt:setVisible(false)
    self.ui.m_winTxt:setVisible(self.showType == 1 or self.showType == 2)
    self.ui.m_sprScore:setVisible(self.showType == 2)
    self.ui.m_seedNode:setVisible(self.showType == 2)
    
    if self.showType == 0 then  -- 荣耀榜文本cell
        self.ui.m_titleTxt:setString(getLang(self.data.name or ""))
        self.ui.m_rankIcon:removeAllChildren()
        local spr = CCLoadSprite:createSprite(string.format("duanwei_%d.png",self.data.rank))
        spr:setScale(0.5)
        self.ui.m_rankIcon:addChild(spr)
        self.ui.m_arrow:setRotation(self.showType == 0 and self.hasShow and 90 or 0)
    elseif self.showType == 1 then -- 荣耀榜信息cell
        local name = data.name
        if string.len(name) > 10 then
            name = CCCommonUtilsForLua:call("subStrByUtf8", name, 0, 10)
            name = name .. "..."
        end
        
        self.ui.m_allianceNameTxt:setString(name)
        self.ui.m_rankTxt:setString(getLang("140023", CC_CMDITOA(tonumber(data.rankNum))))
        self.ui.m_powerTxt:setString(CC_CMDITOA(tonumber(data.score)))
        local win = math.floor(tonumber(data.wins)*100)
        -- local temp = string.format( "%s%%", win)
        -- self.ui.m_winTxt:setString(getLang("140033", temp))
        local temp = data.kingId and string.format( "#%s",data.kingId) or ""--data.kingName
        local abbr = data.abbr or "" 
        local kstr = string.format("%s %s", temp, abbr) --getLang("140031", temp)
        self.ui.m_kingdomTxt:setString(kstr)
        self.dbs8Ctrl:setAllianceFlag(data.icon, self.ui.m_flagNode, 100)
    else --巨龙榜信息cell
        local name = data.name
        if string.len(name) > 10 then
            name = CCCommonUtilsForLua:call("subStrByUtf8", name, 0, 10)
            name = name .. "..."
        end
        self.ui.m_allianceNameTxt:setString(name)
        self.ui.m_rankTxt:setString(getLang("140023", CC_CMDITOA(tonumber(data.rank))))
        local temp = data.serverId and string.format( "#%s",data.serverId) or ""
        self.ui.m_kingdomTxt:setString(temp.." " ..name)
        self.dbs8Ctrl:setAllianceFlag(data.icon, self.ui.m_flagNode, 110)
        self.ui.m_winTxt:setString(data.score or "0")
        
        local seedType = self.dbs8Ctrl:getSeedTypeByRank(data.uid)
        local seedIconPath = "DBS11_zhongzi0"..tostring(seedType)..".png"
		local frame = cc.SpriteFrameCache:getInstance():getSpriteFrame(seedIconPath)
        self.ui.m_seedNode:setVisible(seedType ~= nil and frame ~= nil and tabType ~= RANKTYPE.BEHIND)
        if frame then self.ui.m_sprSeed:setSpriteFrame(frame) end
    end
end

function DragonBattleS8RankCell:onTouchBegan(x, y)
    if isTouchInsideVis(self.ui.m_sprBg, x, y) 
    and isTouchInsideVis(self.view, x, y)
    and (self.showType == 1 or self.showType == 2) then
        self.touchPoint = ccp(x, y)
        return true
    end
    return false
end

function DragonBattleS8RankCell:onTouchEnded(x, y)
    if ccpDistance(self.touchPoint, ccp(x, y)) > 10 then return end    
    local params = {infoType=2,allianceInfo=self.data,showBtn=true}
    local view = Drequire("game.dragonBattle.S11.DragonBattleS11AgainstInfoView"):create(params)
	if view then 
		PopupViewController:addPopupView(view)
	end
end

function DragonBattleS8RankCell:onEnter()
    
end

function DragonBattleS8RankCell:onExit()
    
end

return DragonBattleS8RankCell
