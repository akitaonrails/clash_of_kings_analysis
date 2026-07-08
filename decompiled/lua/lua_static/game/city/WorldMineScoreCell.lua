--@author: mm
--@date: 2017-01-17

--pre decl
local Drequire = Drequire
local Dprint = Dprint


local math = math
local string = string
local cc = cc
local _lang = _lang
local _lang_1 = _lang_1
local _lang_2 = _lang_2
local CCLoadSprite = CCLoadSprite
local isTouchInside = isTouchInside
local CCCommonUtilsForLua = CCCommonUtilsForLua
local CC_ITOA = CC_ITOA
local CC_SECTOA = CC_SECTOA
local CC_CMDITOAL = CC_CMDITOAL

--class
local WorldMineScoreCell = class("WorldMineScoreCell",
    function()
        -- return cc.LayerColor:create(cc.c4b(255,0, 0, 255))
        return cc.LayerColor:create()
    end
)

--fields
WorldMineScoreCell.m_numText = nil --CCSafeObject<CCLabelIF> 
WorldMineScoreCell.m_text1 = nil --CCSafeObject<Label> 
WorldMineScoreCell.m_text2 = nil --CCSafeObject<CCLabelIF> 
WorldMineScoreCell.m_text3 = nil --CCSafeObject<CCLabelIF> 

WorldMineScoreCell.m_sprBG1 = nil --CCSafeObject<CCScale9Sprite> 
WorldMineScoreCell.m_sprBG2 = nil --CCSafeObject<CCScale9Sprite> 
WorldMineScoreCell.m_sprBG3 = nil --CCSafeObject<CCScale9Sprite> 
WorldMineScoreCell.m_numspr1 = nil --CCSafeObject<CCSprite> 
WorldMineScoreCell.m_numspr2 = nil --CCSafeObject<CCSprite> 
WorldMineScoreCell.m_numspr3 = nil --CCSafeObject<CCSprite> 
WorldMineScoreCell.m_sprBG4 = nil --CCSafeObject<CCScale9Sprite> 
WorldMineScoreCell.m_selfheadSpr = nil --CCSafeObject<CCSprite> 
WorldMineScoreCell.m_otherheadSpr = nil --CCSafeObject<CCSprite> 
WorldMineScoreCell.m_Starsprite = nil --CCSafeObject<CCSprite> 

WorldMineScoreCell.m_headNode = nil --CCSafeObject<CCNode> 
WorldMineScoreCell.m_rankNode = nil --CCSafeObject<CCNode>
WorldMineScoreCell.m_hintBGNode = nil --CCSafeObject<CCNode> 
WorldMineScoreCell.m_headImgNode = nil --CCSafeObject<HFHeadImgNode> 
WorldMineScoreCell.m_info = nil --PlayerRankInfo* 
WorldMineScoreCell.m_index = 0 --int 
WorldMineScoreCell.m_startPoint = cc.p(0,0) --CCPoint 
WorldMineScoreCell.m_type = 0 --int 
WorldMineScoreCell.m_touchNode = nil --CCNode*


--functions
function WorldMineScoreCell:create(info, index, type, touchNode) -- WorldMineScoreCell | PlayerRankInfo*,int,int,Node*
    local view = WorldMineScoreCell.new()
    if view:initView(info, index, type, touchNode) == false then
        return nil
    end
    return view
end

function WorldMineScoreCell:initView(info, index, type, touchNode) -- bool | PlayerRankInfo*,int,int,Node*
    if info == nil or index == nil or type == nil or touchNode == nil then
        return false
    end

    self.m_info = info
    self.m_index = index
    self.m_type = type
    self.m_touchNode = touchNode

    local proxy = cc.CCBProxy:create()
    local ccbiURL = "ccbi/WorldMineScoreCell_Lua.ccbi"
    local nodeccb = CCBReaderLoad(ccbiURL, proxy, self)
    if nodeccb == nil then
        Dprint("WorldMineScoreCell loadccb error")
        return false
    else
        Dprint("WorldMineScoreCell loadccb done")
    end

    self.ccbNode = nodeccb
    self:addChild(nodeccb)
    self:setContentSize(nodeccb:getContentSize())

    -- if (self.m_type==7) then
    --     local icon = CCLoadSprite:call("createSprite", "flower_iconNew.png")
    --     self.m_Starsprite:getParent():addChild(icon)
    --     local px, py = self.m_Starsprite:getPosition()
    --     icon:setPosition(px - 50, py)
    -- end
    
    -- self.m_headImgNode = HFHeadImgNode:call("create")

    self:refreshView(info,index,self.m_type)

    registerNodeEventHandler(self)
    registerTouchHandler(self)

    return true
end

function WorldMineScoreCell:refreshView(info, index, type) -- void | PlayerRankInfo*,int,int
    Dprint("WorldMineScoreCell:refreshView index=", index)
    self.m_info = info
    self.m_index = index
    -- self.m_type = type

    --头像部分
    -- self.m_headNode:removeAllChildren()
    -- local pic --Sprite*

    -- local info_pic = self.m_info:getProperty("pic") --string
    -- local info_picVer = self.m_info:getProperty("picVer") --int
    -- local info_uid = self.m_info:getProperty("uid") --string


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
    --     self.m_headImgNode:call("initHeadImgUrl2", self.m_headNode, CCCommonUtilsForLua:call("getCustomPicUrl", info_uid, info_picVer), 1.0, 60, true)
    -- end

    --排名标记部分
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

    --名字部分
    self.m_text1:setString(info.name)
    self.m_text3:setString(info.score)

    --头像部分续？
    -- if (info_uid==gd:getProperty("playerInfo"):getProperty("uid")) then
    --     self.m_selfheadSpr:setVisible(true)
    --     self.m_otherheadSpr:setVisible(false)
    --     self.m_sprBG4:setVisible(true)
    --     self.m_sprBG1:setVisible(false)
    --     self.m_sprBG2:setVisible(false)
    --     self.m_sprBG3:setVisible(false)
    -- else
    --     self.m_selfheadSpr:setVisible(false)
    --     self.m_otherheadSpr:setVisible(true)
    --     self.m_sprBG4:setVisible(false)
    -- end

    -- local allname 
    -- local name = ""

    -- --提前获得，可能有用。
    -- local info_alliancename = self.m_info:getProperty("alliancename") --str
    -- local info_name = self.m_info:getProperty("name") --str
    -- local info_abbr = self.m_info:getProperty("abbr") --str
    -- local info_power = self.m_info:getProperty("power") --ulong
    -- local info_armyKill = self.m_info:getProperty("armyKill") --ulong
    -- local info_level = self.m_info:getProperty("level") --int
    -- local info_armedPoint = self.m_info:getProperty("armedPoint") --int
    -- local info_armedLevel = self.m_info:getProperty("armedLevel") --int
    -- local info_flowerValue = self.m_info:getProperty("flowerValue") --int
    -- local info_serverId = self.m_info:getProperty("serverId") --str
    -- local info_star  = self.m_info:getProperty("star") --int


    -- if (string.len(info_alliancename) ~= 0) then
    --     allname =_lang_1("108596", info_alliancename)
    --     name = "(" .. info_abbr .. ")" .. info_name
    -- elseif (string.len(info_abbr) ~= 0) then
    --     allname = ""
    --     name = "(" .. info_abbr .. ")" .. info_name
    -- else
    --     allname = ""
    --     name = info_name
    -- end

    -- self.m_text2:setString(allname)

    -- if(self.m_type==1) then
    --     self.m_text3:setString(CC_CMDITOAL(info_power))
    -- elseif(self.m_type==2) then
    --     self.m_text3:setString(CC_CMDITOAL(info_armyKill))
    -- elseif(self.m_type==3) then
    --     self:rankWithStarLv()
    -- elseif(self.m_type==4) then
    --     self.m_text3:setString(CC_CMDITOAL(info_level))
    -- elseif (self.m_type==5) then
    --     self.m_text3:setString(CC_ITOA(info_armedPoint))
    -- elseif (self.m_type==6) then
    --     self.m_text3:setString(ArmedRankController:call("getArmedLevelName", info_armedLevel))
    -- elseif (self.m_type==7) then
    --     self.m_text3:setString(CC_CMDITOAL(info_flowerValue))
    -- end
    
    -- if (self.m_type==5 or self.m_type==6) then
    --     if ( string.len(info_serverId) ~= 0 ) then
    --         name = name .. " " .. "#" .. info_serverId
    --     end
    -- end
    -- self.m_text1:setString(name)

    Dprint("WorldMineScoreCell:refreshView() end!")
end

function WorldMineScoreCell:rankWithStarLv()
    --可能有用
    -- local info_star  = self.m_info:getProperty("star") --int
    -- local info_level = self.m_info:getProperty("level") --int
    -- if (info_level >= 30 and info_star > 0) then --//if(self.m_info:level  == 30){  //if(self.m_info:star > 0) then
    --     self.m_Starsprite:setVisible(true)
    --     self.m_text3:setString(CC_CMDITOAL(info_star)) --//self.m_text3:setString(CC_CMDITOAL(self.m_info:level))  //self.m_text3:setString(CC_CMDITOAL(self.m_info:star))
    -- else
    --     self.m_Starsprite:setVisible(false)
    --     self.m_text3:setString(CC_CMDITOAL(info_level))
    -- end
end

function WorldMineScoreCell:onEnter()
    -- CCNode:onEnter()
    self:setTouchEnabled(true)
    -- //CCDirector:sharedDirector():getTouchDispatcher():addTargetedDelegate(this, Touch_Default, false)//
end

function WorldMineScoreCell:onExit()
    self:setTouchEnabled(false)
    -- CCNode:onExit()
end

function WorldMineScoreCell:onTouchBegan(x, y)
    -- if ( not isTouchInside(self.m_touchNode, x, y) ) then
    --     return false
    -- end
    -- if ( isTouchInside(self.m_hintBGNode, x, y) ) then
    --     self.m_startPoint = cc.p(x, y)
    --     return true
    -- end
    -- return false
end

function WorldMineScoreCell:onTOuchMoved(x, y)
    --
end

function WorldMineScoreCell:onTouchEnded(x, y)
    -- if (math.abs(y - self.m_startPoint.y) > 20 or math.abs(x - self.m_startPoint.x) > 20) then
    --     return
    -- end

    -- --提前获得，可能有用。
    -- local info_pic = self.m_info:getProperty("pic") --string
    -- local info_picVer = self.m_info:getProperty("picVer") --int
    -- local info_uid = self.m_info:getProperty("uid") --string
    -- local info_flowerValue = self.m_info:getProperty("flowerValue") --int
    -- local info_name = self.m_info:getProperty("name") --str
    
    -- if (isTouchInside(self.m_hintBGNode, x, y)) then
    --     if( info_uid== gd:getProperty("playerInfo"):getProperty("uid") ) then
    --         local dict = CCDictionary:create()
    --         dict:setObject(CCString:create("RoleInfoView_WithType"), "name")
    --         dict:setObject(CCInteger:create(1), "type")
    --         LuaController:call("openPopViewInLua", dict)
    --         -- PopupViewController:getInstance():addPopupInView(RoleInfoView:create(&GlobalData:shared():playerInfo,1))
    --         return
    --     end

    --     local pop =PlayerInfoBtnPopUpView:call("create")
    --     if (self.m_type == 7) then
    --         pop:call("setFlowerBtn", info_pic, info_picVer, info_flowerValue)
    --     end
    --     pop:call("InitCommonBtns", info_name, info_uid)
    --     PopupViewController:call("addPopupView", pop, false)
    -- end
end

return WorldMineScoreCell


