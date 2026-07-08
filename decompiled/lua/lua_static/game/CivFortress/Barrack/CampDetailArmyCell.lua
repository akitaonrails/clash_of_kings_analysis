---
--- Created by pengzhou.
--- DateTime: 2018/5/24 下午4:46
---

local CampDetailArmyCell = class("CampDetailArmyCell", function()
    return cc.Layer:create()
end)

function CampDetailArmyCell:create()
    CCLoadSprite:call('doResourceByCommonIndex', 204, true)
    CCLoadSprite:call("loadDynamicResourceByName", "armament_face")
    local view = CampDetailArmyCell.new()
    Drequire("game.CivFortress.Barrack.CampDetailArmyCell_ui"):create(view, 0)
    return view
end

function CampDetailArmyCell:setData(army)
    self.m_data =  string.split(army,";")
    self.id = self.m_data[1]
    self.num = self.m_data[2]
    self.star = atoi(CCCommonUtilsForLua:getPropByIdGroup("arms",self.id, "level"))
    local tittle  = CCCommonUtilsForLua:getPropByIdGroup("arms",self.id, "name")
    local picName = ArmyController:call("getArmyIconById", self.id)
    local headIcon = CCLoadSprite:call("createSprite", picName)
    --Dprint("@@",picName)
    CCCommonUtilsForLua:setSpriteMaxSize(headIcon, 85, false)
    headIcon:setAnchorPoint(cc.p(0.5, 0.5))
    self.ui.m_iconNode:removeAllChildren()
    self.ui.m_iconNode:addChild(headIcon)

    self.ui.m_aNameLabel:setString(getLang(tittle))
    self.ui.m_aNumLabel:setString(self.num)

    if tonumber(self.star) == 0 then
        self.star = 1
    end
    --
    local pic1 = CCCommonUtilsForLua:call("getRomanSprite", tonumber(self.star))
    self.ui.m_levelNode:addChild(pic1)


    -- 星级
    if self.m_data[3] and tonumber(self.m_data[3]) >= 1 then
        local starBg = CCLoadSprite:createSprite("soldier_star_lv.png")
        if starBg then
            local iconMaxSize = 30
            CCCommonUtilsForLua:call("setSpriteMaxSize", starBg, iconMaxSize, true)
            self.ui.m_pStar:addChild(starBg)
        end
        local starLabel = cc.LabelBMFont:create(self.m_data[3], "pve_fnt_boss.fnt")
        starLabel:setScale(0.3)
        self.ui.m_pStar:addChild(starLabel)
    end
end

function CampDetailArmyCell:showMarkIcon(  )
    local armInfo = CCCommonUtilsForLua:getPropDictByIdGroup("arms", self.id)
    local arms_remould = armInfo.arms_remould
    if arms_remould == '1' then
        --背景
        local markBG = CCLoadSprite:createSprite("Btn_shoucang.png")
        markBG:setScale(0.5);
        self.ui.m_markIcon:addChild(markBG)
        --角标
        local mark_icon = armInfo.mark_icon..'.png'
        local markIcon = CCLoadSprite:createSprite(mark_icon)
        markIcon:setScale(0.5)
        self.ui.m_markIcon:addChild(markIcon)
    end
end

function CampDetailArmyCell:getNum()
    return self.num
end

function CampDetailArmyCell:setMult(mult)
    if mult then
        local now = math.floor(atoi(mult) * atoi(self.num))
        if now ~= atoi(self.num) then
            local params = {}
            params.lbl = self.ui.m_aNumLabel
            params.showType = 1
            params.value = tostring(now)
            params.isEnough = true
            params.fontSize = 16
            setLabelReduceX(params)
        else
            local params = {}
            params.lbl = self.ui.m_aNumLabel
            params.showType = 0
            setLabelReduceX(params)
        end
    end
end

function CampDetailArmyCell:setStar(star)
    if atoi(star) > 0 then
        local bg = CCLoadSprite:call("createSprite", "soldier_star_lv.png")
        bg:setScale(0.8)
        self.ui.m_pStar:addChild(bg)

        local labelBm = CCLabelIFBMFont:call("create3", star, "pve_fnt_boss.fnt")
        labelBm:call("setFontSize", 8)
        
        local labelNode = tolua.cast(labelBm, "cc.Node")
		labelNode:setPosition(0, -2)
		self.ui.m_pStar:addChild(labelNode)
    end
end

return CampDetailArmyCell