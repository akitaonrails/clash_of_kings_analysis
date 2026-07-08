local QualityBgCell = {
    'hushenfu_white.png',
    'hushenfu_green.png',
    'hushenfu_blue.png',
    'hushenfu_purple.png',
    'hushenfu_orange.png',
    'hushenfu_gold.png'
}

local NewBattleReportEquipment = Drequire("game.NewBattleReport.NewBattleReportEquipment")
local NewBattleReportCommon = Drequire("game.NewBattleReport.NewBattleReportCommon")

local NewBattleReportHeroNode = class("NewBattleReportHeroNode", function() return cc.Layer:create() end )

function NewBattleReportHeroNode:create(isAtk, mailInfo, parentView)
    local view = NewBattleReportHeroNode.new()
    Drequire("game.NewBattleReport.NewBattleReportHeroNode_ui"):create(view)
    if view:initView(isAtk, mailInfo, parentView) then
        return view
    end
end

function NewBattleReportHeroNode:initView(isAtk, mailInfo, parentView)
    self.m_parentView = parentView
    self.m_isAtk = isAtk
    self:loadBadgeRes()
    self.ui.m_nodeAmulet1:setVisible(false)
    self.ui.m_nodeAmulet2:setVisible(false)

    if self.m_isAtk then
        self:setHero(mailInfo:getProperty("atkBattleGenerals"), 1)
        self:setHero(mailInfo:getProperty("defBattleGenerals"), 2)
    else
        self:setHero(mailInfo:getProperty("atkBattleGenerals"), 2)
        self:setHero(mailInfo:getProperty("defBattleGenerals"), 1)
    end
    return true
end

function NewBattleReportHeroNode:setHero(data, index)
    self.ui["m_nodeContent"..index]:setVisible(false)
    self.ui["m_nodeEmpty"..index]:setVisible(false)

    if data then
		data = arrayToLuaTable(data)
		if data and #data > 0 then
            self.ui["m_nodeContent"..index]:setVisible(true)
			data = data[1]
			local _heroId = data.generalId	
			-- 头像
			self.ui["m_picNode_"..index.."_1"]:removeAllChildren()
			local spr = HeroManager.createHeroHead(_heroId, nil, true)--被监禁会脱装默认经典皮肤
			spr:setScale(0.8)
			self.ui["m_picNode_"..index.."_1"]:addChild(spr)
			local heroType = HeroManager.getHeroType(_heroId)
            local frame = CCLoadSprite:call("getSF", NewBattleReportCommon.HERO_BG[atoi(heroType) + 1])
			self.ui["m_cellBg_"..index.."_1"]:setSpriteFrame(frame)
			return
		end
	end
	
	self.ui["m_nodeEmpty"..index]:setVisible(true)
end

function NewBattleReportHeroNode:setEquipList(equipList, index)
    for i=1,6 do
        local v = equipList[i]
        local nodePos = self.ui['m_nodePos_'..index..'_'..i]
        local node = nil
        if v then
            node = NewBattleReportEquipment:create(v, function(equipData)
                local pos = nodePos:getParent():convertToWorldSpace(cc.p(nodePos:getPosition()))
                self.m_parentView:showEquipEffect("Hero", equipData, pos, index, i%3)
            end)
        else
            node = NewBattleReportEquipment:create(v)
        end
        nodePos:addChild(node)
    end
end

function NewBattleReportHeroNode:setAmulet(data, index)
    if not data then
        self.ui["m_nodeAmulet"..index]:setVisible(false)
        return
    end
    self.ui["m_nodeAmulet"..index]:setVisible(true)
    local control = HeroBadgeController:getInstance()
    local config = control:getBadgeBaseById(data.itemId)
    self.ui["m_amuletIcon"..index]:setSpriteFrame(CCLoadSprite:loadResource(config.icon..'.png'))
    self.ui["m_lbStar"..index]:setString('×'..data.star)
    self:setBadgeColorCell(self.ui["m_amuletBg"..index], config.color)
end

function NewBattleReportHeroNode:setBadgeColorCell(spr, color)
    -- 设置颜色
    color = tonumber(color)
    color = color+1
    local image = QualityBgCell[color]
    spr:setSpriteFrame(CCLoadSprite:loadResource(image))
end

function NewBattleReportHeroNode:getHeight()
    return 440
end

function NewBattleReportHeroNode:loadBadgeRes()
    -- 加载信物资源
    CCLoadSprite:call("loadDynamicResourceByName", "hero_badge_face")
    CCLoadSprite:call("loadDynamicResourceByName", "hero_badge3_face")
    CCLoadSprite:call("loadDynamicResourceByName", "hero_badge4_face")
end

function NewBattleReportHeroNode:onClickShowHero1()
	local posBtn = cc.p(self.ui.m_nodeHero1:getPosition())
	local nodePos = self.ui.m_nodeHero1:getParent():convertToWorldSpace(posBtn)
    self.m_parentView:showHeroEffect(1, posBtn, nodePos)
end

function NewBattleReportHeroNode:onClickShowHero2()
	local posBtn = cc.p(self.ui.m_nodeHero2:getPosition())
	local nodePos = self.ui.m_nodeHero2:getParent():convertToWorldSpace(posBtn)
    self.m_parentView:showHeroEffect(2, posBtn, nodePos)
end

----

function NewBattleReportHeroNode:onClickShowAmulet1()
	local posBtn = cc.p(self.ui.m_nodeAmuletPos1:getPosition())
	local nodePos = self.ui.m_nodeAmulet1:getParent():convertToWorldSpace(posBtn)
    self.m_parentView:showAmuletEffect(1, posBtn, nodePos)
end

function NewBattleReportHeroNode:onClickShowAmulet2()
	local posBtn = cc.p(self.ui.m_nodeAmuletPos2:getPosition())
	local nodePos = self.ui.m_nodeAmulet2:getParent():convertToWorldSpace(posBtn)
    self.m_parentView:showAmuletEffect(2, posBtn, nodePos)
end

return NewBattleReportHeroNode