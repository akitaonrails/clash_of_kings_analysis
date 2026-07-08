--[[ 
    最强王国国家单元格
 ]]
local FortressActKingdomNode = class("FortressActKingdomNode", function() return CCLayer:create() end )

function FortressActKingdomNode:create()
    local node = FortressActKingdomNode.new()
    local ccbiName = "FortressActKingdomNode.ccbi"
    if CCCommonUtilsForLua:isFunOpenByKey("2026_fight_throne") then
       ccbiName = "FortressActKingdomNodeV2.ccbi"
    end
    utils.getExtendClass( "Template_ui" ):create(node,ccbiName,0,nil,true,nil)
    CCLoadSprite:call("doResourceByCommonIndex", 7, true)
    return node
end

function FortressActKingdomNode:refreshCell(data, idx)
    -- 背景条
    local sprName = string.format("fortress_di_%d.png", idx)
    local sprBg = CCLoadSprite:call("getSF", sprName)
    if sprBg then
        self.ui.m_sprBg:setScaleY(1.16)
        self.ui.m_sprBg:setSpriteFrame(sprBg)
    end

    -- 左边旗帜
    sprName = string.format("fortress_daqizi_%d.png", idx)
    local sprBanner1 = CCLoadSprite:call("getSF", sprName)
    if sprBanner1 then
        self.ui.m_sprBanner1:setSpriteFrame(sprBanner1)
    end

    -- 右边旗帜
    sprName = string.format("fortress_xiaoqizi_%d.png", idx)
    local sprBanner2 = CCLoadSprite:call("getSF", sprName)
    if sprBanner2 then
        self.ui.m_sprBanner2:setSpriteFrame(sprBanner2)
    end

    -- 国家名
    self.ui.m_labelName:setString(data.name or "")

    -- 远征连胜星级
	if isFunOpenByKey("country_star") then
        local star = atoi(data.countryStar)
        if star <=3 then 
            for i = 1, 3 do
                local sprName = i <= star and "ICON_xingxing01_new.png" or "icon_xingxing02.png"
                local spr = CCLoadSprite:createSprite(sprName)
                spr:setPositionX((i - 2) * 50)
                self.ui.m_nodeStar:addChild(spr)
            end
        else 
            local numLabel = cc.Label:createWithSystemFont(tostring(star), "Helvetica", 50, cc.size(0.0,0))
            numLabel:setColor(cc.c3b(184, 172, 132))
            numLabel:setPositionX(-5)
            numLabel:setAnchorPoint(ccp(1, 0.5))
            self.ui.m_nodeStar:addChild(numLabel)

            local spr = CCLoadSprite:call("createSprite", "ICON_xingxing01_new.png")
            spr:setPositionX(25)
            self.ui.m_nodeStar:addChild(spr)
        end
        self.ui.m_nodeStar:setScale(0.4)
	end

    -- 进度
    local max = 1000000000
	local score = atoi(data.score)
	local pro = score / max
	pro = math.max(0, pro)
	pro = math.min(1, pro)
    self.ui.m_sprProcess:setScaleX(pro * self.ui.m_sprProcess:getScaleX())
	self.ui.m_labelProcess:setString(CC_CMDITOA(score))
    local sprProcessName = string.format("Allance_team_jindutiao0%d.png", idx)
    local sprProcess = CCLoadSprite:call("getSF", sprProcessName)
    if sprProcess then
        self.ui.m_sprProcess:setSpriteFrame(sprProcess)
    end

    -- 积分
    self.ui.m_labelScore:setString(CC_ITOA_K(score))

    if CCCommonUtilsForLua:isFunOpenByKey("2026_fight_throne") then
        local str = data.isDefensive == "1" and getLang("52793475") or getLang("52793474")
        self.ui.m_labelAttack:setString(str)
    end
end

function FortressActKingdomNode:getHeight()
    return self.ui.m_layerRoot:getContentSize().height
end

return FortressActKingdomNode