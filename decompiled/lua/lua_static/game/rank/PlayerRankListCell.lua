--@author: mm
--@date: 2016-12-09

--pre decl
-- local Drequire = Drequire
-- local Dprint = Dprint

-- local math = math
-- local string = string
-- local cc = cc
-- local _lang = _lang
-- local _lang_1 = _lang_1
-- local _lang_2 = _lang_2
-- local CCLoadSprite = CCLoadSprite
-- local isTouchInside = isTouchInside
-- local CCCommonUtilsForLua = CCCommonUtilsForLua
-- local CC_ITOA = CC_ITOA
-- local CC_SECTOA = CC_SECTOA
-- local CC_CMDITOAL = CC_CMDITOAL
-- local gd = GlobalData:call("shared")

--页签切换
-- RankState
RankState = 
{
    Local = 1, -- 本服
    Global = 2, -- 全服
}

--class
local PlayerRankListCell = class("PlayerRankListCell",
    function()
        return cc.LayerColor:create() --cc.c4b(255,0, 0, 255)
    end
)

function PlayerRankListCell:getInfoValue(key)
    if type(self.m_info) == "table" then
        return self.m_info[key]
    end
    return self.m_info:getProperty(key)
end

--fields
PlayerRankListCell.m_numText = nil --CCSafeObject<CCLabelIF> 
PlayerRankListCell.m_text1 = nil --CCSafeObject<Label> 
PlayerRankListCell.m_text2 = nil --CCSafeObject<CCLabelIF> 
PlayerRankListCell.m_text3 = nil --CCSafeObject<CCLabelIF> 

PlayerRankListCell.m_sprBG1 = nil --CCSafeObject<CCScale9Sprite> 
PlayerRankListCell.m_sprBG2 = nil --CCSafeObject<CCScale9Sprite> 
PlayerRankListCell.m_sprBG3 = nil --CCSafeObject<CCScale9Sprite> 
PlayerRankListCell.m_numspr1 = nil --CCSafeObject<CCSprite> 
PlayerRankListCell.m_numspr2 = nil --CCSafeObject<CCSprite> 
PlayerRankListCell.m_numspr3 = nil --CCSafeObject<CCSprite> 
PlayerRankListCell.m_sprBG4 = nil --CCSafeObject<CCScale9Sprite> 
PlayerRankListCell.m_selfheadSpr = nil --CCSafeObject<CCSprite> 
PlayerRankListCell.m_otherheadSpr = nil --CCSafeObject<CCSprite> 
PlayerRankListCell.m_Starsprite = nil --CCSafeObject<CCSprite> 

PlayerRankListCell.m_headNode = nil --CCSafeObject<CCNode> 
PlayerRankListCell.m_rankNode = nil --CCSafeObject<CCNode>
PlayerRankListCell.m_hintBGNode = nil --CCSafeObject<CCNode> 
PlayerRankListCell.m_headImgNode = nil --CCSafeObject<HFHeadImgNode> 
PlayerRankListCell.m_info = nil --PlayerRankInfo* 
PlayerRankListCell.m_index = 0 --int 
PlayerRankListCell.m_startPoint = cc.p(0,0) --CCPoint 
PlayerRankListCell.m_type = 0 --int 
PlayerRankListCell.m_touchNode = nil --CCNode*

PlayerRankListCell.m_pSexSpr = nil --CCSafeObject<CCSprite> 


--functions
function PlayerRankListCell:create(nowPage ,isHide , info, index, type, touchNode  ) -- PlayerRankListCell | PlayerRankInfo*,int,int,Node*
    local view = PlayerRankListCell.new()
    if view:initView(nowPage ,isHide , info, index, type, touchNode ) == false then
        return nil
    end
    return view
end

function PlayerRankListCell:initView(nowPage ,isHide , info, index, type, touchNode) -- bool | PlayerRankInfo*,int,int,Node*
    if info == nil or index == nil or type == nil or touchNode == nil then
        return false
    end

    self.m_info = info
    self.m_index = index
    self.m_type = type
    self.m_touchNode = touchNode
    self.m_isHide = isHide
    self.manIdIsHidden = false

    local proxy = cc.CCBProxy:create()
    local ccbiURL = "PlayerRankCell_Lua.ccbi"
    local nodeccb = CCBReaderLoad(ccbiURL, proxy, self)
    if nodeccb == nil then
        Dprint("PlayerRankListCell loadccb error")
        return false
    else
        Dprint("PlayerRankListCell loadccb done")
    end

    self.ccbNode = nodeccb
    self:addChild(nodeccb)
    self:setContentSize(nodeccb:getContentSize())

    CCLoadSprite:call("loadDynamicResourceByName", "Change_Sex_face")

    if (self.m_type==7) then
        local icon = CCLoadSprite:call("createSprite", "flower_iconNew.png")
        self.m_Starsprite:getParent():addChild(icon)
        local px, py = self.m_Starsprite:getPosition()
        icon:setPosition(px - 50, py)
    end
    
    self.m_headImgNode = HFHeadImgNode:call("create")
    -- self.m_headImgNode:retain()
    self:setData(nowPage, self.m_isHide , info,index,self.m_type)

    registerNodeEventHandler(self)
    registerTouchHandler(self)

    return true
end

function PlayerRankListCell:setData(nowPage ,isHide , info, index, type) -- void | PlayerRankInfo*,int,int
    self.manIdIsHidden = false
    local gd = GlobalData:call("shared")
    self.m_info = info
    self.m_index = index
    self.m_type = type
    self.m_nowPage = nowPage

    self.m_headNode:removeAllChildren()
    local pic --Sprite*

    local info_pic = self:getInfoValue("pic") --string
    local info_picVer = self:getInfoValue("picVer") --int
    local info_uid = self:getInfoValue("uid") --string
    local info_picfraId = self:getInfoValue("picfraId") -- string

    -- if (info_pic == "") then
    --     pic = CCLoadSprite:call("createSprite", "guidePlayerIcon.png")
    --     pic:setScale(0.7)
    -- else
    --     local mpic = info_pic .. ".png"
    --     pic = CCLoadSprite:call("createSprite", mpic, CCLoadSpriteType.CCLoadSpriteType_HEAD_ICON)
    -- end
    -- CCCommonUtilsForLua:setSpriteMaxSize(pic, 60)
    -- self.m_headNode:addChild(pic)
    -- if CCCommonUtilsForLua:call("isUseCustomPic", info_picVer) then
    --     self.m_headImgNode = HFHeadImgNode:call("create")
    --     self.m_headImgNode:call("initHeadImgUrl2", self.m_headNode, CCCommonUtilsForLua:call("getCustomPicUrl", info_uid, info_picVer), 1.0, 60, true)
    -- end
    local head = CCCommonUtilsForLua:call("makeUserHeadIcon",info_uid, info_pic, info_picfraId, info_picVer, 55)
    self.m_headNode:addChild(head)
    self.m_sprBG1:setVisible(false)
    self.m_sprBG2:setVisible(false)
    self.m_sprBG3:setVisible(false)
    self.m_numText:setVisible(false)
    self.m_numspr1:setVisible(false)
    self.m_numspr2:setVisible(false)
    self.m_numspr3:setVisible(false)

    if (self.m_index==0) then
        self.m_sprBG1:setVisible(true)
        self.m_numspr1:setVisible(true)
    elseif(self.m_index==1) then
        self.m_sprBG2:setVisible(true)
        self.m_numspr2:setVisible(true)
    elseif(self.m_index==2) then
        self.m_sprBG3:setVisible(true)
        self.m_numspr3:setVisible(true)
    else
        self.m_numText:setVisible(true)    
        self.m_numText:setString(CC_ITOA(self.m_index+1))
    end

    local gd = GlobalData:call("shared")
    if (info_uid==gd:getProperty("playerInfo"):getProperty("uid")) then
        self.m_selfheadSpr:setVisible(true)
        self.m_otherheadSpr:setVisible(false)
        self.m_sprBG4:setVisible(true)
        self.m_sprBG1:setVisible(false)
        self.m_sprBG2:setVisible(false)
        self.m_sprBG3:setVisible(false)
    else
        self.m_selfheadSpr:setVisible(false)
        self.m_otherheadSpr:setVisible(true)
        self.m_sprBG4:setVisible(false)
    end

    local allname 
    local name = ""

    --提前获得
    local info_alliancename = self:getInfoValue("alliancename") --str
    local info_name = self:getInfoValue("name") --str
    local info_abbr = self:getInfoValue("abbr") --str
    local info_power = self:getInfoValue("power") --ulong
    local info_armyKill = self:getInfoValue("armyKill") --ulong
    local info_level = self:getInfoValue("level") --int
    local info_armedPoint = self:getInfoValue("armedPoint") --int
    local info_armedLevel = self:getInfoValue("armedLevel") --int
    local info_flowerValue = self:getInfoValue("flowerValue") --int
    local info_serverId = self:getInfoValue("serverId") --str
    local info_star  = self:getInfoValue("star") --int
    local info_question_score = self:getInfoValue("questionScore")
    local info_rank_value = self:getInfoValue("rankValue")


    if (not string.isNilOrEmpty(info_alliancename)) then
        allname =_lang_1("108596", info_alliancename)
        name = "(" .. info_abbr .. ")" .. info_name
    elseif (not string.isNilOrEmpty(info_abbr)) then
        allname = ""
        name = "(" .. info_abbr .. ")" .. info_name
    else
        allname = ""
        name = info_name
    end

    self.m_text2:setString(allname)
    self.m_text1:setString(name)
    if(self.m_type==1) then
        self.m_text3:setString(CC_CMDITOAL(info_power))
    elseif(self.m_type==2) then
        self.m_text3:setString(CC_CMDITOAL(info_armyKill))
    elseif(self.m_type==3) then
        self:rankWithStarLv()
    elseif(self.m_type==4) then
        self.m_text3:setString(CC_CMDITOAL(info_level))
    elseif (self.m_type==5) then
        self.m_text3:setString(CC_ITOA(info_armedPoint))
    elseif (self.m_type==6) then
        -- self.m_text3:setString(ArmedRankController:call("getArmedLevelName", info_armedLevel))
        self.m_text3:setString(ArmedRankControllerInLua:getArmedLevelName(info_armedLevel))
    elseif (self.m_type==7) then
        self.m_text3:setString(CC_CMDITOAL(info_flowerValue))
        -- if self.m_isHide == true and info_uid ~= gd:getProperty("playerInfo"):getProperty("uid") then
        if isHide and info_uid == gd:getProperty("playerInfo"):getProperty("uid") then
            self.m_text1:setString(getLang("140473"))
            self.manIdIsHidden = true
        end
        if self:getInfoValue("hideKing") == 1 then
            self.m_text1:setString(getLang("140473"))
            self.manIdIsHidden = true
        end

        -- 鲜花榜性别
        if self.m_pSexSpr and CCCommonUtilsForLua:isFunOpenByKey("show_general_sex") then
            local gender = self:getInfoValue("gender")
            self.m_pSexSpr:setVisible(gender ~= -1)
            if gender == 0 then
                self.m_pSexSpr:initWithSpriteFrame(CCLoadSprite:loadResource("sex_girl_symbol.png"))
            elseif gender == 1 then
                self.m_pSexSpr:initWithSpriteFrame(CCLoadSprite:loadResource("sex_boy_symbol.png"))
            end
        end
    elseif (self.m_type == 10) then
        self.m_text3:setString(CC_ITOA(info_question_score))    
    elseif (self.m_type == 11) then 
        self.m_text3:setString(CC_CMDITOAL(info_rank_value))
        self.m_text1:setString(name .. " " .. "#" .. info_serverId)

    elseif(self.m_type == 12)then
        self.m_text3:setString(CC_CMDITOAL(info_rank_value))
    elseif(self.m_type == 13)then
        self.m_text1:setString(info_name .. " " .. "#" .. info_serverId)
        self.m_text3:setString(info_rank_value)
    elseif (self.m_type == 14) then
        self:rankWithoutStarLv()
    end
    
    if (self.m_type==5 or self.m_type==6) then
        if (not string.isNilOrEmpty(info_serverId)) then
            name = name .. " " .. "#" .. info_serverId
        end
    end

    Dprint("PlayerRankListCell:setData() end!")
end

function PlayerRankListCell:rankWithStarLv()
    local info_star  = self:getInfoValue("star") --int
    local info_level = self:getInfoValue("level") --int
    if (info_level >= 30 and info_star > 0) then --//if(self.m_info:level  == 30){  //if(self.m_info:star > 0) then
        self.m_Starsprite:setVisible(true)
        self.m_text3:setString(CC_CMDITOAL(info_star)) --//self.m_text3:setString(CC_CMDITOAL(self.m_info:level))  //self.m_text3:setString(CC_CMDITOAL(self.m_info:star))
    else
        self.m_Starsprite:setVisible(false)
        self.m_text3:setString(CC_CMDITOAL(info_level))
    end
end

function PlayerRankListCell:rankWithoutStarLv()
    self.m_Starsprite:setVisible(false)
    local info_level = self:getInfoValue("level")
    if tonumber(info_level) > 30 then
        info_level = 30 -- 策划要求这里最大显示30 @策划 张云琦
    end
    self.m_text3:setString(CC_CMDITOAL(info_level))
end

function PlayerRankListCell:onEnter()
    -- CCNode:onEnter()
    self:setTouchEnabled(true)
    -- //CCDirector:sharedDirector():getTouchDispatcher():addTargetedDelegate(this, Touch_Default, false)//
end

function PlayerRankListCell:onExit()
    self:setTouchEnabled(false)
    -- CCNode:onExit()
end

function PlayerRankListCell:onTouchBegan(x, y)
    if ( not isTouchInside(self.m_touchNode, x, y) ) then
        return false
    end
    if ( isTouchInside(self.m_selfheadSpr, x, y) ) then
        self.m_startPoint = cc.p(x, y)
        return true
    end
    return false
end

function PlayerRankListCell:onTOuchMoved(x, y)
    --
end

function PlayerRankListCell:onTouchEnded(x, y)
    if (math.abs(y - self.m_startPoint.y) > 20 or math.abs(x - self.m_startPoint.x) > 20) then
        return
    end

    -- 特殊类型排行不显示领主详情
    if self.m_type == 13 then
        return
    end

    local gd = GlobalData:call("shared")
    --提前获得
    local info_pic = self:getInfoValue("pic") --string
    local info_picVer = self:getInfoValue("picVer") --int
    local info_uid = self:getInfoValue("uid") --string
    local info_flowerValue = self:getInfoValue("flowerValue") --int
    local info_name = self:getInfoValue("name") --str
    
    if (isTouchInside(self.m_selfheadSpr, x, y)) then
        if( info_uid== gd:getProperty("playerInfo"):getProperty("uid") ) then
            local dict = CCDictionary:create()
            dict:setObject(CCString:create("RoleInfoView_WithType"), "name")
            dict:setObject(CCInteger:create(1), "type")
            LuaController:call("openPopViewInLua", dict)
            -- PopupViewController:getInstance():addPopupInView(RoleInfoView:create(&GlobalData:shared():playerInfo,1))
            return
        end

        if self.m_nowPage == RankState.Local or self.m_nowPage == RankState.Global then
            if self.manIdIsHidden then 
                return
            end
            local pop =PlayerInfoBtnPopUpView:call("create")
            if (self.m_type == 7) then
                pop:call("setFlowerBtn", info_pic, info_picVer, info_flowerValue)
            end
            pop:call("InitCommonBtns", info_name, info_uid)
            PopupViewController:call("addPopupView", pop, false)
        end
    end
end

return PlayerRankListCell


