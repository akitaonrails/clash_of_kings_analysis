


local DragonTowerRankListCell = class("DragonTowerRankListCell",
    function()
        return CCTableViewCell:new() --cc.c4b(255,0, 0, 255)
    end
)


function DragonTowerRankListCell:create(info) 

    local view = DragonTowerRankListCell.new()
    if view:initView(info) == false then
        return nil
    end
    return view
end

function DragonTowerRankListCell:initView(info) 
  

    local proxy = cc.CCBProxy:create()
    local ccbiURL = "PlayerRankCell_Lua.ccbi"
    local nodeccb = CCBReaderLoad(ccbiURL, proxy, self)
    if nodeccb == nil then
        Dprint("DragonTowerRankListCell loadccb error")
        return false
    else
        Dprint("DragonTowerRankListCell loadccb done")
    end

    self.ccbNode = nodeccb
    self:addChild(nodeccb)
    self:setContentSize(nodeccb:getContentSize())
    self:setData(info)
    self.m_info =  info
    return true
end

function DragonTowerRankListCell:setData(info) 
    dump(info,' self.DragonTowerRankListCell')
   if(not info) then
     return
   end

   

    local allname 
    local name = ""
    
    local info_alliancename = info["alliancename"]
    local info_abbr = info["abbr"]--str
    local info_name = info["username"]

    if (string.len(info_alliancename) ~= 0) then
        allname =_lang_1("108596", info_alliancename)
        name = "(" .. info_abbr .. ")" .. info_name
    elseif (string.len(info_abbr) ~= 0) then
        allname = ""
        name = "(" .. info_abbr .. ")" .. info_name
    else
        allname = ""
        name = info_name
    end  

    self.m_text2:setString(allname)
    self.m_text1:setString(name)
     
    self.m_text3:setString(CC_CMDITOAL(info["maxlayer"]))

    self.m_sprBG1:setVisible(false)
    self.m_sprBG2:setVisible(false)
    self.m_sprBG3:setVisible(false)
    self.m_sprBG4:setVisible(false)
    self.m_numText:setVisible(false)
    self.m_numspr1:setVisible(false)
    self.m_numspr2:setVisible(false)
    self.m_numspr3:setVisible(false)
    self.m_selfheadSpr:setVisible(false)
    self.m_otherheadSpr:setVisible(true)    
   
    --根据名次不同，表现不同区别
    if(info["rank"] == "1") then        
         self.m_numspr1:setVisible(true)
         self.m_sprBG1:setVisible(true)
    elseif (info["rank"] == "2") then
         self.m_numspr2:setVisible(true)
         self.m_sprBG2:setVisible(true)
    elseif (info["rank"] == "3") then
         self.m_numspr3:setVisible(true)
         self.m_sprBG2:setVisible(true)
    else 
         self.m_numText:setVisible(true)
         self.m_numText:setString(CC_ITOA(info["rank"]))
    end  

   
    --自己头像框
    local playerInfo = GlobalData:call("shared"):getProperty("playerInfo")
    local myUid = playerInfo:getProperty("uid")
    if(myUid == info.uid)then
        self.m_otherheadSpr:setVisible(false)
        self.m_selfheadSpr:setVisible(true)
        self.m_sprBG4:setVisible(true)
        self.m_sprBG1:setVisible(false)
        self.m_sprBG2:setVisible(false)
        self.m_sprBG3:setVisible(false)
    end


    self.m_headNode:removeAllChildren()
    local pic = nil
    if(info.pic == "") then
        pic = CCLoadSprite:call("createSprite", "guidePlayerIcon.png")      
        pic:setScale(0.7)
    else
        local mpic = info.pic .. ".png";
        pic = CCLoadSprite:call("createSprite", mpic, CCLoadSpriteType.CCLoadSpriteType_HEAD_ICON)       
    end

    CCCommonUtilsForLua:setSpriteMaxSize(pic, 60)
    
    self.m_headNode:addChild(pic);
    
    if CCCommonUtilsForLua:call("isUseCustomPic", info.picVer) then
        self.m_headImgNode = HFHeadImgNode:call("create")
        self.m_headImgNode:call("initHeadImgUrl2", self.m_headNode, CCCommonUtilsForLua:call("getCustomPicUrl", info.uid,info.picVer ), 1.0, 60, true)
    end
   

    Dprint("DragonTowerRankListCell:setData() end!")
end



function DragonTowerRankListCell:onEnter()
    -- CCNode:onEnter()
   -- self:setTouchEnabled(true)
    -- //CCDirector:sharedDirector():getTouchDispatcher():addTargetedDelegate(this, Touch_Default, false)//
end

function DragonTowerRankListCell:onExit()
    --self:setTouchEnabled(false)
    -- CCNode:onExit()
end



function DragonTowerRankListCell:touchFunc()

local playerInfo = GlobalData:call("shared"):getProperty("playerInfo")
    local myUid = playerInfo:getProperty("uid")
    if(myUid == self.m_info.uid)then

        local dict = CCDictionary:create()
        dict:setObject(CCString:create("RoleInfoView_WithType"), "name")
        dict:setObject(CCInteger:create(1), "type")
        LuaController:call("openPopViewInLua", dict)
        --PopupViewController:getInstance():addPopupInView(RoleInfoView:create(&GlobalData:shared():playerInfo,1))

     else
        local pop =PlayerInfoBtnPopUpView:call("create")            
        pop:call("InitCommonBtns", self.m_info.username, self.m_info.uid)
        PopupViewController:call("addPopupView", pop, false)

    end

end



return DragonTowerRankListCell


