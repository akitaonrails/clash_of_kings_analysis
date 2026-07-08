-- 新海域王国排行cell
local SW_KingdomRankCell = class("SW_KingdomRankCell",
    function()
        return cc.Layer:create()
    end
)

SW_KingdomRankCell.__index = SW_KingdomRankCell

local subTitle = {
	"80000034", -- 东部海岛
	"80000035", -- 东南海岛
	"80000036", -- 南部海岛
	"80000037", -- 西南海岛
	"80000038", -- 西部海岛
	"80000039", -- 西北海岛
	"80000040", -- 北部海岛
	"80000041", -- 东北海岛
}

function SW_KingdomRankCell:create(data)
    local ret = SW_KingdomRankCell.new()
	Drequire("game.seaWar.SW_KingdomRankCell_ui"):create(ret)
	if ret:initView(data) then
		return ret
    end
    return nil
end

function SW_KingdomRankCell:initView(data)
    self.swCtrl = require("game.seaWar.SW_Controller").getInstance()
    registerTouchHandler(self)
    self:setTouchEnabled(true)
    self:setSwallowsTouches(false)
    return true
end

function SW_KingdomRankCell:refreshCell(data, idx)
    -- dump(data, "SW_KingdomRankCell:refreshCell", 10)
    self.data = data
    self.parent = data.parent
    self.rankId = data.rankId
    self.idx = idx
    self.canAward = -1
    self.rank = atoi(data.rank)
    self.ui.m_bgName:setVisible(false)
    
    if data.campId then -- 阵营排名
        self.ui.m_rankTxt:setString(getLang("140023", CC_CMDITOA(tonumber(data.rank))))
        self.ui.m_lblScore:setString(CC_CMDITOA(tonumber(data.score)))
        self.ui.m_lblScore1:setString("")
        self.ui.m_lblScore2:setString("")
        -- local temp = string.format( "#%s",data.lid or "")
        -- local kstr = getLang("140031", temp)
        self.ui.m_kingdomTxt:setString(getLang(subTitle[atoi(data.pos)+1] or ""))
        self.ui.m_boxOpen:setVisible(false)
        self.type = 2
        self.ui.m_sprScore:setPositionY(80)
        self.ui.m_lblScore:setPositionY(80)
        self.ui.m_flagNode:removeAllChildren()
        if data.info then
            local name = data.info.name or ""
            self.ui.m_bgName:setVisible(name ~= "")
            self.ui.m_lblKingName:setString(name)
            local head = data.info.pic or "g044"
            head = head .. ".png"
            local uid = data.info.uid
            local picVer = data.info.picVer
            local picfraId = data.info.picfraId
            local picSpr = CCCommonUtilsForLua:call("makeUserHeadIcon", uid, head, picfraId, picVer, 90)
            self.ui.m_flagNode:addChild(picSpr)
        end
    else -- 普通王国排名
        local name = data.name or ""
        self.ui.m_bgName:setVisible(name ~= "")
        self.ui.m_lblKingName:setString(name)
        self.ui.m_rankTxt:setString(getLang("140023", CC_CMDITOA(tonumber(data.rank))))
        self.ui.m_lblScore:setString(CC_CMDITOA(tonumber(data.score)))
        local temp = string.format( "#%s",data.server or "")
        local kstr = getLang("140031", temp)
        self.ui.m_kingdomTxt:setString(kstr)
        self.ui.m_lblScore1:setString(string.format("%s:%s", getLang("80000135"), data.buildScore))
        self.ui.m_lblScore2:setString(string.format("%s:%s", getLang("80000134"), data.noBuildScore))
        self.type = 1
        self.canAward = atoi(data.canAward)

        self.ui.m_boxClose:setVisible(self.canAward == -1 or self.canAward == 0)
        self.ui.m_boxOpen:setVisible(self.canAward == 1)
        CCCommonUtilsForLua:setSpriteGray(self.ui.m_boxClose, self.canAward == -1)
        self.ui.m_boxParNode:removeAllChildren()
        if self.canAward == 0 then
            self:addParticle()
        end
        local banner = data.country
        if banner == nil or banner == "" then
            banner = "UN"
        end
        if banner == "CN" 
        or banner == "HK" 
        or banner == "TW" 
        or banner == "MO" then
            banner = "COK"
        end
        banner = banner .. ".png"
        if not GlobalData:call("shared"):call("checkModelAllow","showAllFlags") then 
            banner = "COK.png"
        end
		local spr = CCLoadSprite:call("createSprite", banner)
        CCCommonUtilsForLua:call("setSpriteMaxSize", spr, 94, true)
        self.ui.m_flagNode:removeAllChildren()
        self.ui.m_flagNode:addChild(spr)
    end
end

function SW_KingdomRankCell:addParticle( )
	-- 显示可领取特效
    
	local prefix = "Feedback_"
	local count = 4
	for i = 2, count do
		local particle = ParticleController:call("createParticle", prefix .. i)
		particle:setPositionType(1)
		particle:setContentSize(cc.size(1000, 1000))
		self.ui.m_boxParNode:addChild(particle)
	end
end

function SW_KingdomRankCell:onEnter()
    
end

function SW_KingdomRankCell:onExit()
    
end

function SW_KingdomRankCell:onTouchBegan(x, y)
    self.m_touchPoint = cc.p(x, y)
    if self.parent:isVisible() 
    and isTouchInsideVis(self.ui.m_touchLayer, x, y) then 
        return true
    end

    return false
end

function SW_KingdomRankCell:onTouchMoved(x, y)
end

function SW_KingdomRankCell:onTouchEnded(x, y)
    if (ccpDistance(self.m_touchPoint, ccp(x, y)) > 10) then return end
    if isTouchInsideVis(self.ui.m_touchLayer, x, y)  then
        if self.type == 1 then
            if self.canAward == 0 then
                self.swCtrl:reqKVKKingRankReward()
            else
                self.swCtrl:getRankRewardData(self.rankId, getLang("80000172"))
            end
        else
            local params = self.swCtrl.pveBuffShow[self.rank] or {}
            local view = Drequire("game.seaWar.SW_MainInfoDetailView"):create(params)
            PopupViewController:addPopupView(view)
        end
    end
end

return SW_KingdomRankCell
