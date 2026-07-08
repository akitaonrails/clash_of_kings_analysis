FindResTileViewCCB = FindResTileViewCCB or {}
ccb["FindResTileViewCCB"] = FindResTileViewCCB

local CC_ITOA = tostring
local ccud = cc.UserDefault:getInstance()

WorldGuideType = 
{
    CityGuide = 0,--城点
    FoodGuide = 1,--粮
    WoodGuide = 2,--木
    IronGuide = 3,--铁
    StoneGuide = 4,--银
    GoldGuide = 5,--金
    RelicGuide = 6,--遗迹
    MonsterGuide = 7,--野怪
    BarbarianGuide = 8, --野蛮人城堡
    RBFoodGuide = 9,-- 资源战粮 RB = resource battle
    RBWoodGuide = 10,-- 资源战木
    RBIronGuide = 11,-- 资源战铁
    RBStoneGuide = 12,-- 资源战银
    RBSpdToolGuide = 13, -- 资源战中的加速道具地格类型
    RBSpeToolGuide = 14, -- 资源战中的特殊道具地格类型
    NewResBattle = 15,-- 新资源战
    FineIronGuide = 16,   --【Awen】精铁矿

    ANGER_SETTLEMENT = 18,  --不稳定A 18 游侠聚落 英雄   传奇点数
    FORGE_SETTLEMENT = 19,   --不稳定B 19 锻冶聚落 装备   武装点数
    TAMER_SETTLEMENT = 20,   --不稳定C 20 驯师聚落 龙技能 空域点数
    SAVANT_SETTLEMENT = 21,  --不稳定D 21 学者聚落 战技书 传承点数
    DISCIPLE_SETTLEMENT = 22,--不稳定E 22 信徒聚落 护身符 信念点数
    EVANGEL_SETTLEMENT = 23, --不稳定F 23 福音聚落 神器   韵律点数
    ALCHEMY_SETTLEMENT = 24; --不稳定G 24 炼金聚落 科技类 智慧点数
}

TipsWithPicView = class("TipsWithPicView", function() return PopupBaseView:call("create") end)
TipsWithPicView.__index = TipsWithPicView

function TipsWithPicView:create(type)
    local ret = TipsWithPicView.new()
    if ret:initView(type) == false then
      return nil
    end
    return ret
end

function TipsWithPicView:initView(type)
    if (self:init(true,0) == false) then
        return false;
    end

    self:setHDPanelFlag(true);
    CCLoadSprite:call("doResourceByCommonIndex",505, true);
    CCLoadSprite:call("doResourceByCommonIndex",501, true);
    self.m_type = tonumber(type)

    local proxy = cc.CCBProxy:create()
    local ccbiUrl = "TipsWithPicView_lua.ccbi"
    local tmpCCB = CCBReaderLoad(ccbiUrl, proxy, self)
    self:addChild(tmpCCB)
    local winSize = getWinSize()
    self:setContentSize(winSize)
    -- self:call("setModelLayerOpacity",0)

    self.m_scrollView = CCScrollView:create(self.m_infoList:getContentSize())
    self.m_scrollView:setDirection(kCCScrollViewDirectionVertical);
    self.m_infoList:removeAllChildren()
    self.m_infoList:addChild(self.m_scrollView)

    local height = 0
    local h1 = 0
    local h2 = 0
    local h = 0
    local dy = 20
    local p1Y = 0

    if self.m_type == WorldGuideType.GoldGuide then
        self.m_infoLabel1:setString( getLang("108764", getLang("108581")) )
        self.m_infoLabel2:setString( getLang("108768") )
        self.m_infoLabel3:setString( getLang("108777") )
        self.m_infoLabel4:setString( getLang("108766", getLang("108581")) )
        self.m_infoLabel5:setString( getLang("108778") )
        self.m_infoLabel5:setString( getLang("108767", getLang("108581")) )
        self.m_infoLabel5:setString( getLang("108779") )
        local pic1 = CCLoadSprite:call("createSprite","guide_info_gold_2.png")
        pic1:setAnchorPoint(ccp(0,0))
        self.m_spriteNode1:addChild(pic1)
        self.m_spriteNode1:addChild( self:addPic("0021.png", "tile_pop_icon1.png", ""))
        self.m_spriteNode2:addChild( self:addPic("0021.png", "tile_pop_icon4.png", "world_occupy_other.png"))
        
        local h3 = 0
        height = height+270
        h = self.m_infoLabel3:getContentSize().height * self.m_infoLabel3:getScaleY()
        height = height+h
        height = height+dy
        h1 = height

        height = height+270
        h = self.m_infoLabel5:getContentSize().height * self.m_infoLabel5:getScaleY()
        height = height+h
        height = height+dy
        h2 = height - h1

        height = height+270
        h = self.m_infoLabel7:getContentSize().height * self.m_infoLabel7:getScaleY()
        height = height+h
        height = height+dy
        h3 = height - h2 - h1

        self.m_scrollView:addChild(self.m_infoNode1)
        self.m_scrollView:addChild(self.m_infoNode2)
        self.m_scrollView:addChild(self.m_infoNode3)
        self.m_infoNode3:setPositionY(h3)
        self.m_infoNode2:setPositionY(h2+h3)
        self.m_infoNode1:setPositionY(height)
    elseif self.m_type == WorldGuideType.CityGuide or self.m_type == WorldGuideType.BarbarianGuide or self.m_type == WorldGuideType.MonsterGuide or self.m_type == WorldGuideType.RelicGuide then
        if self.m_type == WorldGuideType.CityGuide then
            self.m_infoLabel1:setString( getLang("108880") )
            self.m_infoLabel2:setString( getLang("108909") )
            self.m_infoLabel3:setString( getLang("108889").."\n"..getLang("108890") )
            local pic1 = CCLoadSprite:call("createSprite","guide_difang.png")
            pic1:setAnchorPoint(ccp(0,0))
            self.m_spriteNode1:addChild(pic1)
        elseif self.m_type == WorldGuideType.BarbarianGuide then
            self.m_infoLabel1:setString( getLang("108880") )
            self.m_infoLabel2:setString( getLang("165003") )
            self.m_infoLabel3:setString( getLang("165004") )
            local pic1 = CCLoadSprite:call("createSprite","guide_difang.png")
            pic1:setAnchorPoint(ccp(0,0))
            self.m_spriteNode1:addChild(pic1)
        elseif self.m_type == WorldGuideType.MonsterGuide then
            self.m_infoLabel1:setString( getLang("108880") )
            self.m_infoLabel2:setString( getLang("108908") )
            self.m_infoLabel3:setString( getLang("108886").."\n"..getLang("108887") )
            local pic1 = CCLoadSprite:call("createSprite","guide_guaiwu.png")
            pic1:setAnchorPoint(ccp(0,0))
            self.m_spriteNode1:addChild(pic1)
        elseif self.m_type == WorldGuideType.RelicGuide then
            self.m_infoLabel1:setString( getLang("108765") )
            self.m_infoLabel2:setString( getLang("108765") )
            self.m_infoLabel3:setString( getLang("108780") )
            local pic1 = CCLoadSprite:call("createSprite","guide_info_mazz.png")
            pic1:setAnchorPoint(ccp(0,0))
            self.m_spriteNode1:addChild(pic1)
        end
        self.m_infoNode2:setVisible(false)
        self.m_infoNode3:setVisible(false)
        height = self.m_infoList:getContentSize().height
        self.m_scrollView:addChild(self.m_infoNode1)
    else
        if self.m_type == WorldGuideType.FoodGuide then
            self.m_infoLabel1:setString( getLang("108764", getLang("102013")) )
            self.m_infoLabel2:setString( getLang("108766", getLang("102013")) )
            self.m_infoLabel3:setString( getLang("108769") )
            self.m_infoLabel4:setString( getLang("108767", getLang("102013")) )
            self.m_infoLabel5:setString( getLang("108770") )
            self.m_spriteNode1:addChild( self:addPic("0020.png", "tile_pop_icon1.png", "") )
            self.m_spriteNode2:addChild( self:addPic("0020.png", "tile_pop_icon4.png", "world_occupy_other.png") )
        elseif self.m_type == WorldGuideType.RBFoodGuide then
            self.m_infoLabel1:setString( getLang("108764", getLang("153012")) )
            self.m_infoLabel2:setString( getLang("108766", getLang("153012")) )
            self.m_infoLabel3:setString( getLang("153029") )
            self.m_infoLabel4:setString( getLang("108767", getLang("153012")) )
            self.m_infoLabel5:setString( getLang("153030") )
            self.m_spriteNode1:addChild( self:addPic("0020.png", "tile_pop_icon1.png", ""))
            self.m_spriteNode2:addChild( self:addPic("0020.png", "tile_pop_icon4.png", "world_occupy_other.png"))
        elseif self.m_type == WorldGuideType.WoodGuide then
            self.m_infoLabel1:setString( getLang("108764", getLang("102011")) )
            self.m_infoLabel2:setString( getLang("108766", getLang("102011")) )
            self.m_infoLabel3:setString( getLang("108771") )
            self.m_infoLabel4:setString( getLang("108767", getLang("102011")) )
            self.m_infoLabel5:setString( getLang("108772") )
            self.m_spriteNode1:addChild( self:addPic("0017.png", "tile_pop_icon1.png", "") )
            self.m_spriteNode2:addChild( self:addPic("0017.png", "tile_pop_icon4.png", "world_occupy_other.png") )
        elseif self.m_type == WorldGuideType.RBWoodGuide then
            self.m_infoLabel1:setString( getLang("108764", getLang("153009")) )
            self.m_infoLabel2:setString( getLang("108766", getLang("153009")) )
            self.m_infoLabel3:setString( getLang("153020") )
            self.m_infoLabel4:setString( getLang("108767", getLang("153009")) )
            self.m_infoLabel5:setString( getLang("153021") )
            self.m_spriteNode1:addChild( self:addPic("0017.png", "tile_pop_icon1.png", ""))
            self.m_spriteNode2:addChild( self:addPic("0017.png", "tile_pop_icon4.png", "world_occupy_other.png"))
        elseif self.m_type == WorldGuideType.IronGuide then
            self.m_infoLabel1:setString( getLang("108764", getLang("102012")) )
            self.m_infoLabel2:setString( getLang("108766", getLang("102012")) )
            self.m_infoLabel3:setString( getLang("108773") )
            self.m_infoLabel4:setString( getLang("108767", getLang("102012")) )
            self.m_infoLabel5:setString( getLang("108774") )
            self.m_spriteNode1:addChild( self:addPic("0019.png", "tile_pop_icon1.png", ""))
            self.m_spriteNode2:addChild( self:addPic("0019.png", "tile_pop_icon4.png", "world_occupy_other.png"))
        elseif self.m_type == WorldGuideType.RBIronGuide then
            self.m_infoLabel1:setString( getLang("108764", getLang("153011")) )
            self.m_infoLabel2:setString( getLang("108766", getLang("153011")) )
            self.m_infoLabel3:setString( getLang("153026") )
            self.m_infoLabel4:setString( getLang("108767", getLang("153011")) )
            self.m_infoLabel5:setString( getLang("153027") )
            self.m_spriteNode1:addChild( self:addPic("0019.png", "tile_pop_icon1.png", ""))
            self.m_spriteNode2:addChild( self:addPic("0019.png", "tile_pop_icon4.png", "world_occupy_other.png"))
        elseif self.m_type == WorldGuideType.RBSpdToolGuide then
            self.m_infoLabel1:setString( getLang("108764", getLang("153007")) )
            self.m_infoLabel2:setString( getLang("108766", getLang("153007")) )
            self.m_infoLabel3:setString( getLang("153035") )
            self.m_infoLabel4:setString( getLang("108767", getLang("153007")) )
            self.m_infoLabel5:setString( getLang("153036") )
            self.m_spriteNode1:addChild( self:addPic("ziyuanzhan_01.png", "tile_pop_icon1.png", ""))
            self.m_spriteNode2:addChild( self:addPic("ziyuanzhan_01.png", "tile_pop_icon4.png", "world_occupy_other.png"))
        elseif self.m_type == WorldGuideType.RBSpeToolGuide then
            self.m_infoLabel1:setString( getLang("108764", getLang("153008")) )
            self.m_infoLabel2:setString( getLang("108766", getLang("153008")) )
            self.m_infoLabel3:setString( getLang("153032") )
            self.m_infoLabel4:setString( getLang("108767", getLang("153008")) )
            self.m_infoLabel5:setString( getLang("153033") )
            self.m_spriteNode1:addChild( self:addPic("ziyuanzhan_02.png", "tile_pop_icon1.png", ""))
            self.m_spriteNode2:addChild( self:addPic("ziyuanzhan_02.png", "tile_pop_icon4.png", "world_occupy_other.png"))
        elseif self.m_type == WorldGuideType.NewResBattle then
            -- 149613   王国秘藏采集说明
            self.m_infoLabel1:setString( getLang("149613") )
            self.m_infoLabel2:setString( "")
            self.m_infoLabel3:setString( getLang("149614") )
            self.m_infoLabel4:setString( "" )
            self.m_infoLabel5:setString( getLang("149615") )
            self.m_spriteNode1:addChild( self:addPic("ziyuanzhan_02.png", "tile_pop_icon1.png", ""))
            self.m_spriteNode2:addChild( self:addPic("ziyuanzhan_02.png", "tile_pop_icon4.png", "world_occupy_other.png"))
        elseif self.m_type == WorldGuideType.StoneGuide then
            self.m_infoLabel1:setString( getLang("108764", getLang("102010")) )
            self.m_infoLabel2:setString( getLang("108766", getLang("102010")) )
            self.m_infoLabel3:setString( getLang("108775") )
            self.m_infoLabel4:setString( getLang("108767", getLang("102010")) )
            self.m_infoLabel5:setString( getLang("108776") )
            self.m_spriteNode1:addChild( self:addPic("0018.png", "tile_pop_icon1.png", ""))
            self.m_spriteNode2:addChild( self:addPic("0018.png", "tile_pop_icon4.png", "world_occupy_other.png"))
        elseif self.m_type == WorldGuideType.RBStoneGuide then
            self.m_infoLabel1:setString( getLang("108764", getLang("153010")) )
            self.m_infoLabel2:setString( getLang("108766", getLang("153010")) )
            self.m_infoLabel3:setString( getLang("153023") )
            self.m_infoLabel4:setString( getLang("108767", getLang("153010")) )
            self.m_infoLabel5:setString( getLang("153024") )
            self.m_spriteNode1:addChild( self:addPic("0018.png", "tile_pop_icon1.png", ""))
            self.m_spriteNode2:addChild( self:addPic("0018.png", "tile_pop_icon4.png", "world_occupy_other.png"))
        elseif self.m_type == WorldGuideType.FineIronGuide then   --【Awen】精铁矿 
            self.m_infoLabel1:setString( getLang("108764", getLang("690001")) ) --108764={0}采集说明    690001=精铁矿
            self.m_infoLabel2:setString( getLang("108766", getLang("690001")) ) --108766=占领{0}
            self.m_infoLabel3:setString( getLang("690002") )                    --690002=1：占领精铁矿：派遣部队占领选好的精铁矿，不同等级精铁矿含有精铁量不同；采集完成后部队会带着采集的精铁自动返回返回王国，系统会将具体信息发至邮箱内。
            self.m_infoLabel4:setString( getLang("108767", getLang("690001")) ) --108767=抢占{0}
            self.m_infoLabel5:setString( getLang("690003") )                    --690003=2：抢占精铁矿：当精铁矿已有其他领主占领时，可以选择抢占；攻击并战胜对方后，部队会自动占领该农田进行采集。
            self.m_spriteNode1:addChild( self:addPic("0042.png", "tile_pop_icon1.png", ""))
            self.m_spriteNode2:addChild( self:addPic("0042.png", "tile_pop_icon4.png", "world_occupy_other.png"))
        end
        
        height = height+270
        p1Y = self.m_infoLabel3:getPositionY()
        h = self.m_infoLabel3:getContentSize().height * self.m_infoLabel3:getScaleY()
        height = height+h
        height = height+dy
        self.m_infoNode2:setPositionY(p1Y - height)
        h1 = height

        height = height+270
        h = self.m_infoLabel5:getContentSize().height * self.m_infoLabel5:getScaleY()
        height = height+h
        height = height+dy
        h2 = height - h1

        self.m_infoNode3:setVisible(false)

        self.m_scrollView:addChild(self.m_infoNode1)
        self.m_scrollView:addChild(self.m_infoNode2)
        self.m_infoNode2:setPositionY(h2)
        self.m_infoNode1:setPositionY(height)
    end

    self.m_scrollView:setContentSize(cc.size(self.m_infoList:getContentSize().width, height))
    self.m_scrollView:setContentOffset(ccp(0, self.m_infoList:getContentSize().height - self.m_scrollView:getContentSize().height))
    

    local function touchHandle( eventType, x, y )
        if eventType == "began" then
            return self:onTouchBegan(x, y)
        elseif eventType == "moved" then

        else
            self:onTouchEnded(x, y)
        end
    end
    self:registerScriptTouchHandler(touchHandle)

    local function onNodeEvent( event )
        if event == "enter" then
            self:onEnter()
        elseif event == "exit" then
            self:onExit()
        end
    end
    self:registerScriptHandler(onNodeEvent)
    
    return true;
end

function TipsWithPicView:addPic(resourceIcon, icon1, icon2)
    local node = cc.Node:create()
    local bg = CCLoadSprite:call("createSprite","intro_bg.png")
    bg:setScale(2.0)
    bg:setAnchorPoint(ccp(0, 0));
    node:addChild(bg)

    local sprite = CCLoadSprite:call("createSprite",resourceIcon)
    node:addChild(sprite)
    CCCommonUtilsForLua:call("setSpriteMaxSize", sprite, 240, true)
    sprite:setAnchorPoint(ccp(0.5, 0))
    sprite:setPosition(ccp(150,0))

    if icon1 ~= "" then
        local btn = CCLoadSprite:call("createSprite","bnt_02.png")
        local icon = CCLoadSprite:call("createSprite",icon1)
        local arrow = CCLoadSprite:call("createSprite","UI_world_Arrow.png")
        node:addChild(btn)
        node:addChild(icon)
        node:addChild(arrow)
        btn:setPosition(ccp(283,157))
        icon:setPosition(btn:getPosition())
        arrow:setFlipX(true)
        local ptY = btn:getPositionY()
        local ptX = btn:getPositionX()-(btn:getContentSize().width/2)+15
        arrow:setPosition( ccp(ptX, ptY) )
    end

    if icon2 ~= "" then
        local icon2Sprite = CCLoadSprite:call("createSprite",icon2)
        node:addChild(icon2Sprite)
        icon2Sprite:setPosition(ccp(150, 155))
    end

    return node
end

function TipsWithPicView:onEnter()
    self:call("setTouchEnabled",true)
end

function TipsWithPicView:onExit()
    self:call("setTouchEnabled",false);
end

function TipsWithPicView:onTouchBegan(x, y)
    if (isTouchInside(self.m_infoList, x, y)) then
        return false
    end
    return true
end

function TipsWithPicView:onTouchEnded(x, y)
    if (isTouchInside(self.m_infoList, x, y) == false) then
        self:call("closeSelf")
    end
end

function TipsWithPicView:onCloseBtnClick()
    self:call("closeSelf")
end