-- 无尽的试炼关卡详情cell
local PveLevelDetailInfoCell = class("PveLevelDetailInfoCell", function()
    return cc.Layer:create()
end)

function PveLevelDetailInfoCell:create()
    local view = PveLevelDetailInfoCell.new()
    Drequire("game.Training.PveLevelDetailInfoCell_ui"):create(view, 0)
    if view:initView() then
		return view
    end
    return nil
end

function PveLevelDetailInfoCell:initView()
    
    registerTouchHandler(self)
    self:setTouchEnabled(true)
    self:setSwallowsTouches(false)
    return true
end

function PveLevelDetailInfoCell:setData(data, idx)
    self.data = data
    self.idx = idx
    if self.idx == 1 then
        self.cellHeight = 245
        self.ui.m_nodeRank1:setVisible(true)
        self.ui.m_lblName1:setString(data.name or "")
        self.ui.m_lblAttack1:setString(CC_ITOA_K(tonumber(data.powerVal or 0)))
        self.ui.m_lblGold1:setString(data.seeCost or 0)
        self.ui.m_lblGold2:setString(getLang("52052086"))
        self.ui.m_lblGold3:setString(getLang("52052115", data.gold or 0))

        for k, v in ipairs(data.armyArray or {}) do
            self:setArmyData(k, v)
        end

        self.ui.m_btnSoldierConfig:setVisible(data.uid ~= utils.getSelfUid())

        if atoi(data.payed) == 1 then
            self.ui.m_lblGold1:setVisible(false)
            self.ui.m_sprCoin:setVisible(false)
            self.ui.m_lblGold2:setPositionX(90)
        else
            self.ui.m_lblGold1:setVisible(true)
            self.ui.m_sprCoin:setVisible(true)
            self.ui.m_lblGold2:setPositionX(130)
        end
    else
        self.cellHeight = 65
        self.ui.m_nodeRank2:setVisible(true)
        self.ui.m_lblName2:setString(data.name or "")
        self.ui.m_lblAttack2:setString(CC_ITOA_K(tonumber(data.powerVal or 0)))
        self.ui.m_sprRank2:setVisible(idx == 2)
        self.ui.m_sprRank3:setVisible(idx == 3)
    end  
end

function PveLevelDetailInfoCell:setArmyData(index, data)
    local id = data.armyId
    local num = data.armyNum
    local star = tonumber(id) % 100 + 1
    local tittle  = CCCommonUtilsForLua:getPropByIdGroup("arms",id, "name")
    local picName = ArmyController:call("getArmyIconById", id)
    local headIcon = CCLoadSprite:call("createSprite", picName)
    CCCommonUtilsForLua:setSpriteMaxSize(headIcon, 85)
    headIcon:setAnchorPoint(cc.p(0.5, 0.5))
    self.ui["m_iconNode" .. index]:removeAllChildren()
    self.ui["m_iconNode" .. index]:addChild(headIcon)

    self.ui["m_lblSoldier" .. index]:setString(num)

    if tonumber(star) == 0 then
        star = 1
    end
  
    local pic1 = CCCommonUtilsForLua:call("getRomanSprite", tonumber(star))
    self.ui["m_levelNode" .. index]:addChild(pic1)

    -- 星级
    if data[3] and tonumber(data[3]) >= 1 then
        local starBg = CCLoadSprite:createSprite("soldier_star_lv.png")
        if starBg then
            local iconMaxSize = 30
            CCCommonUtilsForLua:call("setSpriteMaxSize", starBg, iconMaxSize, true)
            self.ui["m_pStar" .. index]:addChild(starBg)
        end
        local starLabel = cc.LabelBMFont:create(data[3], "pve_fnt_boss.fnt")
        starLabel:setScale(0.3)
        self.ui["m_pStar" .. index]:addChild(starLabel)
    end
end

function PveLevelDetailInfoCell:getCellHeight()
    return self.cellHeight
end

function PveLevelDetailInfoCell:onClickSoldierConfig()
	utils.requestServer( 'endlessChall.getTop1Report', {{"stage",CCInteger:create(atoi(self.data.level))}, {"uid",CCString:create(self.data.uid)}}, nil, function ( tbl )
        -- dump( tbl, 'endlessChall.getTop1Report,,,' , 10)
        if tbl.isSame then
            if tbl.report then
                local params = luaTableToDict(tbl)
                openSpecialBattleReport(params, eBattleType.eBattleType_NEW_GENERAL_CHALLENGE, 1)
            end
        else
            postNotification("MsgPveLevelDetailInfoView")
        end
        postNotification("MsgHeroPveCheckTop1Report")
    end )
end

function PveLevelDetailInfoCell:onTouchBegan(x, y)
    if (isTouchInside(self.ui.m_sprAtt1, x, y) and self.idx == 1) 
    or (isTouchInside(self.ui.m_sprAtt2, x, y) and self.idx > 1) then
        self.touchPoint = ccp(x, y)
        local curView = PopupViewController:call("getCurrentPopupView")
        if curView then
            if self.m_descNode then
                self.m_descNode:removeFromParent()
                self.m_descNode=nil 
            end
            self.m_descNode = self:createDesNode(getLang("52052121"))
            curView:addChild(self.m_descNode)
            local newPos = curView:convertToNodeSpace(cc.p(x, y))
            local winsize = cc.Director:getInstance():getIFWinSize()
            local contentSize = self.m_descNode:getContentSize()
            local posX = newPos.x
            local posY = newPos.y + contentSize.height * 0.5 + 10
            if posX < contentSize.width * 0.5 + 10 then
                posX = contentSize.width * 0.5 + 10
            elseif posX > winsize.width - (contentSize.width * 0.5 + 10) then
                posX = winsize.width - (contentSize.width * 0.5 + 10)
            end
            if posY > winsize.height - (contentSize.height * 0.5 + 10) then
                posY = winsize.height - (contentSize.height * 0.5 + 10)
            end
            self.m_descNode:setPosition(posX, posY)
            self.m_descNode:setVisible(true)
        end
        return true
    end
    return false
end

function PveLevelDetailInfoCell:createDesNode(des)
    local node = cc.Node:create()
    node:setContentSize(cc.size(200, 100))

    local sprBg = CCLoadSprite:call("createScale9Sprite","Items_tips2.png");
    sprBg:setInsetBottom(10);
    sprBg:setInsetLeft(10);
    sprBg:setInsetRight(10);
    sprBg:setInsetTop(10);
    sprBg:setAnchorPoint(ccp(0.5,0.5));
    sprBg:setPosition(ccp(0, 0));
    sprBg:setContentSize(cc.size(200,100));
    node:addChild(sprBg)

    local lbl = cc.Label:createWithSystemFont(des, "Helvetica", 20, cc.size(0.0,0))
    lbl:setColor(cc.c3b(234,207,164))
    lbl:setDimensions(170, 0)
    lbl:setPosition(cc.p(5, 0))
    node:addChild(lbl)
    
    return node 
end

function PveLevelDetailInfoCell:onTouchMoved(x, y)
    if ccpSquareDistance(ccp(x, y), self.touchPoint) > 100 then
        if self.m_descNode then
            self.m_descNode:setVisible(false)
        end
	end
end

function PveLevelDetailInfoCell:onTouchEnded(x, y)
    if ccpDistance(self.touchPoint, ccp(x, y)) > 10 then return end    
    if self.m_descNode then
        self.m_descNode:setVisible(false)
    end
end

return PveLevelDetailInfoCell