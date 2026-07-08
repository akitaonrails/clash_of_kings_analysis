-- require("lua_static.initLib")
local DATALIST = {}
local ROOTPATH = ""
local RANKTYPE = 1
--
-- class KingRightsRankCell
-- 

KingRightsRankLuaCell  = KingRightsRankLuaCell or {}
ccb["KingRightsRankLuaCell"] = KingRightsRankLuaCell

KingRightsRankCell = class("KingRightsRankCell", function() return cc.Layer:create()  end )
KingRightsRankCell.__index = KingRightsRankCell

function KingRightsRankCell:create(idx)
    local node = KingRightsRankCell.new()
    if node:initView(idx) == true then
        return node
    end
    return nil
end
function KingRightsRankCell:initView(idx)
    --print("KingRightsRankCell:initView")
    local dic1 = CCDictionary:create()
    if self:init() == true then
      -- self.myUID = GlobalData:shared():getPlayerInfo():getProperty("uid")
      self.myUID = GlobalData:comFunc("getPlayerInfo", 0):getProperty("uid")
      loadLuaResource(ROOTPATH .. "/resources/kingrights.plist")
      local headFile = cc.FileUtils:getInstance():getWritablePath() .. "dresource/HeadIcon.plist"
      loadLuaResource(headFile)
      local  proxy = cc.CCBProxy:create()
      local ccbiURL = "KingRightsRankLuaCell.ccbi"
      local node = CCBReaderLoad(ccbiURL,proxy,KingRightsRankLuaCell)
      if node ~= nil then
        if nil ~= KingRightsRankLuaCell["m_hintBGNode"] then
          self.m_hintBGNode = tolua.cast(KingRightsRankLuaCell["m_hintBGNode"],"cc.Node")
        end
        if nil == self.m_hintBGNode then
          return false
        end
        if nil ~= KingRightsRankLuaCell["m_sprBG1"] then
          self.m_sprBG1 = tolua.cast(KingRightsRankLuaCell["m_sprBG1"],"ccui.Scale9Sprite")
        end
        if nil == self.m_sprBG1 then
          return false
        end
        if nil ~= KingRightsRankLuaCell["m_sprBG2"] then
          self.m_sprBG2 = tolua.cast(KingRightsRankLuaCell["m_sprBG2"],"ccui.Scale9Sprite")
        end
        if nil == self.m_sprBG2 then
          return false
        end
        if nil ~= KingRightsRankLuaCell["m_sprBG3"] then
          self.m_sprBG3 = tolua.cast(KingRightsRankLuaCell["m_sprBG3"],"ccui.Scale9Sprite")
        end
        if nil == self.m_sprBG3 then
          return false
        end
        if nil ~= KingRightsRankLuaCell["m_sprBG4"] then
          self.m_sprBG4 = tolua.cast(KingRightsRankLuaCell["m_sprBG4"],"ccui.Scale9Sprite")
        end
        if nil == self.m_sprBG4 then
          return false
        end
        if nil ~= KingRightsRankLuaCell["m_headNode"] then
          self.m_headNode = tolua.cast(KingRightsRankLuaCell["m_headNode"],"cc.Node")
        end
        if nil == self.m_headNode then
          return false
        end
        if nil ~= KingRightsRankLuaCell["m_otherheadSpr"] then
          self.m_otherheadSpr = tolua.cast(KingRightsRankLuaCell["m_otherheadSpr"],"cc.Sprite")
        end
        if nil == self.m_otherheadSpr then
          return false
        end
        if nil ~= KingRightsRankLuaCell["m_selfheadSpr"] then
          self.m_selfheadSpr = tolua.cast(KingRightsRankLuaCell["m_selfheadSpr"],"cc.Sprite")
        end
        if nil == self.m_selfheadSpr then
          return false
        end
        if nil ~= KingRightsRankLuaCell["m_text1"] then
          self.m_text1 = tolua.cast(KingRightsRankLuaCell["m_text1"],"cc.Label")
        end
        if nil == self.m_text1 then
          return false
        end
        if nil ~= KingRightsRankLuaCell["m_text2"] then
          self.m_text2 = tolua.cast(KingRightsRankLuaCell["m_text2"],"cc.Label")
        end
        if nil == self.m_text2 then
          return false
        end
        if nil ~= KingRightsRankLuaCell["m_text3"] then
          self.m_text3 = tolua.cast(KingRightsRankLuaCell["m_text3"],"cc.Label")
        end
        if nil == self.m_text3 then
          return false
        end
        if nil ~= KingRightsRankLuaCell["m_numspr1"] then
          self.m_numspr1 = tolua.cast(KingRightsRankLuaCell["m_numspr1"],"cc.Sprite")
        end
        if nil == self.m_numspr1 then
          return false
        end
        if nil ~= KingRightsRankLuaCell["m_numspr2"] then
          self.m_numspr2 = tolua.cast(KingRightsRankLuaCell["m_numspr2"],"cc.Sprite")
        end
        if nil == self.m_numspr2 then
          return false
        end
        if nil ~= KingRightsRankLuaCell["m_numspr3"] then
          self.m_numspr3 = tolua.cast(KingRightsRankLuaCell["m_numspr3"],"cc.Sprite")
        end
        if nil == self.m_numspr3 then
          return false
        end
        if nil ~= KingRightsRankLuaCell["m_numText"] then
          self.m_numText = tolua.cast(KingRightsRankLuaCell["m_numText"],"cc.LabelBMFont")
        end
        if nil == self.m_numText then
          return false
        end
            
        -- self.m_headImgNode = HFHeadImgNode:create()
        self.m_headImgNode = HFHeadImgNode:comFunc("create", 0)
        self:setData(idx)
        local function onNodeEvent(event)
          if event == "enter" then
          elseif event == "exit" then
            self:onExit()
          end
        end
        self:addChild(node)
        self:setContentSize(node:getContentSize())
        self.ccbNode = node
        self.ccbNode:registerScriptHandler(onNodeEvent)
      end
    end
    return true
end

function KingRightsRankCell:setData(idx)
    --print("KingRightsRankCell:setData1")
    local dic1 = CCDictionary:create()
    local pStr1 = nil
    self.index = idx
    self.params = DATALIST[idx]
    self.m_headNode:removeAllChildren()
    self.m_headImgNode = HFHeadImgNode:comFunc("create", 0)
    --print("KingRightsRankCell:setData2")
    local pic = nil
    if self.params["pic"] == "" then
        --print("KingRightsRankCell:setData3")
        -- pic = CCLoadSprite:createSprite("guidePlayerIcon.png")
        dic1:setObject(CCString:create(tostring("guidePlayerIcon.png")), "1")
        pic = CCLoadSprite:comFunc("createSprite", dic1)
        pic:setScale(0.7)
    else
        --print("KingRightsRankCell:setData4")
        local mpic = self.params["pic"] .. ".png"
        -- pic = CCLoadSprite:createSprite(mpic,7)
        dic1:setObject(CCString:create(tostring(mpic)), "1")
        dic1:setObject(CCInteger:create(7), "2")
        pic = CCLoadSprite:comFunc("createSprite", dic1)
    end
    --print("KingRightsRankCell:setData5")
    -- CCCommonUtilsForLua:setSpriteMaxSize(pic, 60)
    dic1:setObject(pic, "1")
    dic1:setObject(CCInteger:create(60), "2")
    CCCommonUtilsForLua:comFunc("setSpriteMaxSize", dic1)

    self.m_headNode:addChild(pic)
    --print("KingRightsRankCell:setData6")
    -- if CCCommonUtilsForLua:isUseCustomPic(self.params["picVer"]) == true then
    dic1:setObject(CCInteger:create(tonumber(self.params["picVer"])), "1")
    if CCCommonUtilsForLua:comFunc("isUseCustomPic", dic1):getValue() == true then
        --print("KingRightsRankCell:setData7")
        -- self.m_headImgNode:initHeadImgUrl2(self.m_headNode, CCCommonUtilsForLua:getCustomPicUrl(self.params["uid"], self.params["picVer"]), 1.0, 60, true)
        dic1:setObject(CCString:create(tostring(self.params["uid"])), "1")
        dic1:setObject(CCInteger:create(tonumber(self.params["picVer"])), "2")
        pStr1 = CCCommonUtilsForLua:comFunc("getCustomPicUrl", dic1)
        dic1:setObject(self.m_headNode, "1")
        dic1:setObject(pStr1, "2")
        dic1:setObject(CCFloat:create(1.0), "3")
        dic1:setObject(CCFloat:create(60), "4")
        dic1:setObject(CCBool:create(true), "5")
        self.m_headImgNode:comFunc("initHeadImgUrl2", dic1)
    end
    --print("KingRightsRankCell:setData8")
    self.m_sprBG1:setVisible(false)
    --print("KingRightsRankCell:setData8_____1")
    self.m_sprBG2:setVisible(false)
    --print("KingRightsRankCell:setData8_____2")
    self.m_sprBG3:setVisible(false)
    --print("KingRightsRankCell:setData8_____3")
    self.m_numText:setVisible(false)
    --print("KingRightsRankCell:setData8_____4")
    self.m_numspr1:setVisible(false)
    --print("KingRightsRankCell:setData8_____5")
    self.m_numspr2:setVisible(false)
    --print("KingRightsRankCell:setData8_____6")
    self.m_numspr3:setVisible(false)
    --print("KingRightsRankCell:setData9")
    if idx==1 then
        --print("KingRightsRankCell:setData10")
        self.m_sprBG1:setVisible(true)
        self.m_numspr1:setVisible(true)
    elseif idx==2 then
        --print("KingRightsRankCell:setData11")
        self.m_sprBG2:setVisible(true)
        self.m_numspr2:setVisible(true)
    elseif idx==3 then
        --print("KingRightsRankCell:setData12")
        self.m_sprBG3:setVisible(true)
        self.m_numspr3:setVisible(true)
    else
        --print("KingRightsRankCell:setData13")
        self.m_numText:setVisible(true)
        self.m_numText:setString(tostring(idx))
    end
    --print("KingRightsRankCell:setData14")
    if self.params["uid"]== self.myUID then
        self.m_selfheadSpr:setVisible(true)
        self.m_otherheadSpr:setVisible(false)
        self.m_sprBG4:setVisible(true)
        self.m_sprBG1:setVisible(false)
        self.m_sprBG2:setVisible(false)
        self.m_sprBG3:setVisible(false)
        --print("KingRightsRankCell:setData16")
    else
        self.m_selfheadSpr:setVisible(false)
        self.m_otherheadSpr:setVisible(true)
        self.m_sprBG4:setVisible(false)
        --print("KingRightsRankCell:setData17")
    end
    --print("KingRightsRankCell:setData18")
    local allname = ""
    local name = ""
    if self.params["alliancename"] ~= nil then
        if self.params["alliancename"] == "" then
            allname = ""
            name = self.params["name"]
        else
            dic1:setObject(CCString:create(tostring("108596")), "1")
            dic1:setObject(CCString:create(tostring(self.params["alliancename"])), "2")
            allname = LuaController:comFunc("getLang1", dic1):getCString()
            -- allname = LuaController:getLang1("108596",self.params["alliancename"])
            name = "(" .. self.params["abbr"] .. ")" .. self.params["name"]
        end
    else
        allname = ""
        name = self.params["name"]
    end
    --print("KingRightsRankCell:setData19")
    if string.len(allname)==0 then
      self.m_text1:setPositionY(self.m_text2:getPositionY() + 15)
    else
      self.m_text1:setPositionY(self.m_text2:getPositionY() + 30)
    end
    self.m_text2:setString(allname)
    -- self.m_text3:setString(LuaController:getCMDLang(self.params["contributeSum"]))
    dic1:setObject(CCString:create(tostring(self.params["contributeSum"])), "1")
    self.m_text3:setString(LuaController:comFunc("getCMDLang", dic1):getCString())
    --print("KingRightsRankCell:setData20")
    self.m_text1:setString(name)
    --print("KingRightsRankCell:setData21")
end
function KingRightsRankCell:onExit()
    if nil ~= self.ccbNode then
        self.ccbNode:unregisterScriptHandler()
    end
    local chechV = "2.0.13"
    local dic1 = CCDictionary:create()
    dic1:setObject(CCString:create(tostring(chechV)), "1")
    if CCCommonUtilsForLua:comFunc("checkVersion", dic1):getValue() == true then
    -- if CCCommonUtilsForLua:checkVersion(chechV) == true then
      local targetPlatform = cc.Application:getInstance():getTargetPlatform()
      if (3 == targetPlatform) then
        releaseLuaResourceForAndroid(ROOTPATH .. "/resources/" , "kingrights")
        releaseLuaResourceForAndroid(cc.FileUtils:getInstance():getWritablePath() .. "dresource/","HeadIcon")
      else
        releaseLuaResource(ROOTPATH .. "/resources/kingrights")
        releaseLuaResource(cc.FileUtils:getInstance():getWritablePath() .. "dresource/HeadIcon")
      end
    end
end
function KingRightsRankCell:getUID()
    if self.params ~= nil then
        return self.params["uid"]
    end
    return ""
end
function KingRightsRankCell:getUName()
    if self.params ~= nil then
        return self.params["name"]
    end
    return ""
end




--
--  class KingRightsRankView
--

KingRightsRankLuaView  = KingRightsRankLuaView or {}
ccb["KingRightsRankLuaView"] = KingRightsRankLuaView

KingRightsRankView = class("KingRightsRankView",
    function()
        return PopupBaseView:comFunc("create", 0)
    end
)
KingRightsRankView.__index = KingRightsRankView
function KingRightsRankView:create(path,params)
    local view = KingRightsRankView.new()
    if view:initView(path,params) == true then
        return view
    end
    return nil
end
function KingRightsRankView:initView(path,params)
    --print("KingRightsRankView:initView____1")
    local dic1 = CCDictionary:create()
    self.path = path
    RANKTYPE = params

    -- if self:init(true,0) == false then
    local dic0 = CCDictionary:create()
    dic0:setObject(CCBool:create(true), "1")
    dic0:setObject(CCInteger:create(0), "2")
    if self:comFunc("init", dic0):getValue() == false then
        return false
    end
    --print("KingRightsRankView:initView____2")
    self.ctrl = require("game.kingrights.KingRightsController").getInstance()
    
    dic1:setObject(CCBool:create(true), "1")
    -- self:setHDPanelFlag(true)
    self:comFunc("setHDPanelFlag", dic1)
    local strPath = string.format(path)
    ROOTPATH = strPath
    loadLuaResource(ROOTPATH .. "/resources/kingrights.plist")
    
    -- self.isPad = CCCommonUtilsForLua:isIosAndroidPad()
    self.isPad = CCCommonUtilsForLua:comFunc("isIosAndroidPad", 0):getValue()
    --print("KingRightsRankView:initView____3")
    local  proxy = cc.CCBProxy:create()
    KingRightsRankLuaView.onTipBtnClick = function()
        self:onTipBtnClick()
    end
    --print("KingRightsRankView:initView____4")
    local ccbiURL = "KingRightsRankLuaView.ccbi"
    local nodeccb = CCBReaderLoad(ccbiURL,proxy,KingRightsRankLuaView)
    if nodeccb == nil then
        return false
    end
    --print("KingRightsRankView:initView____5")
    if nil ~= KingRightsRankLuaView["m_buildBG"] then
        self.m_buildBG = tolua.cast(KingRightsRankLuaView["m_buildBG"],"ccui.Scale9Sprite")
    end
    if nil == self.m_buildBG then
        return false
    end
    
    if nil ~= KingRightsRankLuaView["m_bgNode"] then
        self.m_bgNode = tolua.cast(KingRightsRankLuaView["m_bgNode"],"cc.Node")
    end
    if nil == self.m_bgNode then
        return false
    end
    --print("KingRightsRankView:initView____6")
    if nil ~= KingRightsRankLuaView["m_titleNode"] then
        self.m_titleNode = tolua.cast(KingRightsRankLuaView["m_titleNode"],"cc.Node")
    end
    if nil == self.m_titleNode then
        return false
    end
    if nil ~= KingRightsRankLuaView["m_listNode"] then
        self.m_listNode = tolua.cast(KingRightsRankLuaView["m_listNode"],"cc.LayerColor")
    end
    if nil == self.m_listNode then
        return false
    end
    if nil ~= KingRightsRankLuaView["m_timeNode"] then
        self.m_timeNode = tolua.cast(KingRightsRankLuaView["m_timeNode"],"cc.Node")
    end
    if nil == self.m_timeNode then
        return false
    end
    if nil ~= KingRightsRankLuaView["m_textTitle1"] then
        self.m_textTitle1 = tolua.cast(KingRightsRankLuaView["m_textTitle1"],"cc.Label")
    end
    if nil == self.m_textTitle1 then
        return false
    end
    if nil ~= KingRightsRankLuaView["m_textTitle2"] then
        self.m_textTitle2 = tolua.cast(KingRightsRankLuaView["m_textTitle2"],"cc.Label")
    end
    if nil == self.m_textTitle2 then
        return false
    end
    if nil ~= KingRightsRankLuaView["m_timeTitleText"] then
        self.m_timeTitleText = tolua.cast(KingRightsRankLuaView["m_timeTitleText"],"cc.Label")
    end
    if nil == self.m_timeTitleText then
        return false
    end
    if nil ~= KingRightsRankLuaView["m_lblTip"] then
        self.m_lblTip = tolua.cast(KingRightsRankLuaView["m_lblTip"],"cc.Label")
    end
    if nil == self.m_lblTip then
        return false
    end
    
    --print("KingRightsRankView:initView____7")
    self:setContentSize(nodeccb:getContentSize())
    local screenSize = cc.Director:getInstance():getIFWinSize()
    local versionDict = CCDictionary:create()
    versionDict:setObject(CCString:create(tostring("5.19.0")), "1")
    if CCCommonUtilsForLua:comFunc("checkVersion", versionDict):getValue() then
        screenSize = getWinSize()
    end
    local changeY = 0
    local bgNode = cc.Node:create()
    self.m_bgNode:addChild(bgNode)
    local cSize = cc.size(0,0)
    local hCnt = 0
    if self.isPad == true then
        cSize = cc.size(1536, 2048)
        changeY = screenSize.height - 2048
        hCnt = math.ceil(screenSize.height/250)
    else
        cSize =  cc.size(640, 852)
        changeY = screenSize.height - 852
        hCnt = math.ceil(screenSize.height / 100)
    end 
    hCnt = hCnt + 1
    self:setContentSize(cSize)
    for i=1,hCnt do
        --print(i)
        -- local sprBG = CCLoadSprite:createSprite("technology_09.png")
        dic1:setObject(CCString:create(tostring("technology_09.png")), "1")
        local sprBG = CCLoadSprite:comFunc("createSprite", dic1)

        sprBG:setAnchorPoint(cc.p(0,0))
        bgNode:addChild(sprBG)
        sprBG:setPosition(0,100*(i-1))
    end
    if self.isPad == true then
        bgNode:setScale(2.5)
        bgNode:setPosition(-320*2.5,0-changeY-cSize.height*0.5)
        changeY = changeY / 2.4
    else
        bgNode:setPosition(-320,0-changeY-cSize.height*0.5)
    end
    local buildBGSize = self.m_buildBG:getContentSize()
    self.m_buildBG:setContentSize(cc.size(buildBGSize.width,buildBGSize.height + changeY))
    self.m_listNode:setPositionY(self.m_listNode:getPositionY() - changeY)
    local listSize = self.m_listNode:getContentSize()
    self.m_listNode:setContentSize(cc.size(listSize.width,listSize.height+changeY))
    listSize = self.m_listNode:getContentSize()

    --print("KingRightsRankView:initView____12")
    
    self:addChild(nodeccb)
    self.ccbNode = nodeccb
        
    local function onNodeEvent(event)
        if event == "enter" then
            local dic2 = CCDictionary:create()
            dic2:setObject(CCString:create(tostring("146378")), "1")
            local pStr2 = LuaController:comFunc("getLang", dic2)
            dic2:setObject(pStr2, "1")
            self:comFunc("setTitleName", dic2)
            -- self:setTitleName(LuaController:getLang("146378"))
        elseif event == "exit" then
            self:onExit()
        end
    end
    self.ccbNode:registerScriptHandler(onNodeEvent)
    --print("KingRightsRankView:initView____13")
    
    dic1:setObject(CCString:create(tostring("170042")), "1")
    local pStr1 = LuaController:comFunc("getLang", dic1)
    dic1:setObject(CCString:create(tostring("108104")), "1")
    dic1:setObject(pStr1, "2")
    self.m_timeTitleText:setString(LuaController:comFunc("getLang1", dic1):getCString())

    -- self.m_timeTitleText:setString(LuaController:getLang1("108104",LuaController:getLang("170042")))
    -- self.m_textTitle1:setString(LuaController:getLang("110000"))
    dic1:setObject(CCString:create(tostring("110000")), "1")
    self.m_textTitle1:setString(LuaController:comFunc("getLang", dic1):getCString())

    -- self.m_textTitle2:setString(LuaController:getLang("146379"))
    dic1:setObject(CCString:create(tostring("146379")), "1")
    self.m_textTitle2:setString(LuaController:comFunc("getLang", dic1):getCString())


    -- init tableView
    self.m_tabView = cc.TableView:create(listSize)
    --print("KingRightsRankView:initView____14")
    self.m_tabView:setDirection(cc.SCROLLVIEW_DIRECTION_VERTICAL)
    --print("KingRightsRankView:initView____15")
    self.m_tabView:setVerticalFillOrder(cc.TABLEVIEW_FILL_TOPDOWN)
    --print("KingRightsRankView:initView____16")
    self.m_tabView:setDelegate()
    --print("KingRightsRankView:initView____17")
    self.m_listNode:addChild(self.m_tabView)
    --print("KingRightsRankView:initView____18")
    self.m_tabView:registerScriptHandler(KingRightsRankView.scrollViewDidScroll,cc.SCROLLVIEW_SCRIPT_SCROLL)
    self.m_tabView:registerScriptHandler(KingRightsRankView.tableCellTouched,cc.TABLECELL_TOUCHED)
    self.m_tabView:registerScriptHandler(KingRightsRankView.cellSizeForTable,cc.TABLECELL_SIZE_FOR_INDEX)
    self.m_tabView:registerScriptHandler(KingRightsRankView.tableCellAtIndex,cc.TABLECELL_SIZE_AT_INDEX)
    self.m_tabView:registerScriptHandler(KingRightsRankView.numberOfCellsInTableView,cc.NUMBER_OF_CELLS_IN_TABLEVIEW)
    --print("KingRightsRankView:initView____20")
    
    local dic2 = CCDictionary:create()
    local cSid = self.ctrl:getKingRightsInCurrentServerId()
    if cSid ~= nil then
      local ccdict = CCDictionary:create()
      ccdict:setObject(CCString:create(tostring(cSid)),"serverid")
      -- LuaController:getInstance():sendCMD("silver.contribute.rank",ccdict)
      dic2:setObject(CCString:create(tostring("silver.contribute.rank")), "1")
      dic2:setObject(ccdict, "2")
      LuaController:comFunc("sendCMD", dic2)
    else
      -- LuaController:getInstance():sendCMD("silver.contribute.rank") 
      dic2:setObject(CCString:create(tostring("silver.contribute.rank")), "1")
      LuaController:comFunc("sendCMD", dic2)
    end
    return true
end
function KingRightsRankView.scrollViewDidScroll(view)
end

function KingRightsRankView.tableCellTouched(tab,cell)
    -- print("ActivityExcView__cell touched at index: " .. cell:getIdx())
    if cell ~= nil then 
        local node = cell:getChildByTag(100)
        if node ~= nil then
            local uid = node:getUID()
            local name = node:getUName()
            if name ~= "" then
                if uid ~= "" then
                    -- local dic1 = CCDictionary:create()
                    -- -- local pop = PlayerInfoBtnPopUpView:create()
                    -- local pop = TemporaryViewNoticController:comFunc("PlayerInfoBtnPopUpView:create", 0)
                    -- -- pop:InitCommonBtns(name, uid)
                    -- dic1:setObject(pop, "1")
                    -- TemporaryViewNoticController:comFunc("PlayerInfoBtnPopUpView:InitCommonBtns", dic1)
                    -- -- PopupViewController:getInstance():addPopupView(pop, false)
                    -- dic1:setObject(pop, "1")
                    -- dic1:setObject(CCBool:create(false), "2")
                    -- PopupViewController:comFunc("addPopupView", dic1)
                end
            end
        end
    end
end

function KingRightsRankView.cellSizeForTable(tab,idx) 
    return 620, 110
end

function KingRightsRankView.tableCellAtIndex(tab, idx)
    --print("KingRightsRankView.tableCellAtIndex [" .. idx .."]")
    if DATALIST == nil then
        --print("KingRightsRankView.tableCellAtIndex data nil ")
        return nil
    end
    if idx >= table.getn(DATALIST) then
        --print("KingRightsRankView.tableCellAtIndex idx larger ")
        return nil
    end
    local cell = tab:dequeueCell()
    if cell ~= nil then
        local node = cell:getChildByTag(100)
        if node ~= nil then
            node:setData(id+1)
        end
    else
        local node = KingRightsRankCell:create(idx+1)
        if node ~= nil then
            node:setTag(100)
            cell = cc.TableViewCell:new()
            cell:addChild(node)
        end
    end
    return cell
end

function KingRightsRankView.numberOfCellsInTableView(tab)
    if DATALIST == nil then
        return 0
    end
    return table.getn(DATALIST)
end
function KingRightsRankView:onExit()
    if nil ~= self.ccbNode then
        self.ccbNode:unregisterScriptHandler()
    end
    local chechV = "2.0.13"
    -- if CCCommonUtilsForLua:checkVersion(chechV) == true then
    local dic1 = CCDictionary:create()
    dic1:setObject(CCString:create(tostring(chechV)), "1")
    if CCCommonUtilsForLua:comFunc("checkVersion", dic1):getValue() == true then
        local targetPlatform = cc.Application:getInstance():getTargetPlatform()
        if (3 == targetPlatform) then
            releaseLuaResourceForAndroid(ROOTPATH .. "/resources/" , "kingrights")
        else
            releaseLuaResource(ROOTPATH .. "/resources/kingrights")
        end
    end
end
function KingRightsRankView:onTipBtnClick()
  -- LuaController:showTipsView(LuaController:getLang("146380"))
  local dic1 = CCDictionary:create()
  dic1:setObject(CCString:create(tostring("146380")), "1")
  local pStr1 = LuaController:comFunc("getLang", dic1)
  dic1:setObject(pStr1, "1")
  LuaController:comFunc("showTipsView", dic1)
end
function KingRightsRankView:CMDCallbackForLua(cmdname,data)
    local dic1 = CCDictionary:create()
    if cmdname == "silver.contribute.rank" then
        -- local ref = tolua.cast(data,"cc.Ref")
        -- local backTab = LuaController:getInstance():getDicLuaData(ref)
        local backTab = dictToLuaTable(data)
        if backTab["errorCode"] ~= nil then
            return
        end
        if backTab["myRanking"] ~= nil then
            if tonumber(backTab["myRanking"]) > 0 then
                dic1:setObject(CCString:create(tostring("108104")), "1")
                dic1:setObject(CCString:create(tostring(backTab["myRanking"])), "2")
                self.m_timeTitleText:setString(LuaController:comFunc("getLang1", dic1):getCString())
              -- self.m_timeTitleText:setString(LuaController:getLang1("108104",tostring(backTab["myRanking"])))
            else
              -- self.m_timeTitleText:setString(LuaController:getLang1("108104",LuaController:getLang("170042")))
                dic1:setObject(CCString:create(tostring("170042")), "1")
                local pStr1 = LuaController:comFunc("getLang", dic1)
                dic1:setObject(CCString:create(tostring("108104")), "1")
                dic1:setObject(pStr1, "2")
                self.m_timeTitleText:setString(LuaController:comFunc("getLang1", dic1):getCString())
           end
        else
          -- self.m_timeTitleText:setString(LuaController:getLang1("108104",LuaController:getLang("170042")))
            dic1:setObject(CCString:create(tostring("170042")), "1")
            local pStr1 = LuaController:comFunc("getLang", dic1)
            dic1:setObject(CCString:create(tostring("108104")), "1")
            dic1:setObject(pStr1, "2")
            self.m_timeTitleText:setString(LuaController:comFunc("getLang1", dic1):getCString())
        end
        if backTab["serverRanking"] ~= nil then
          DATALIST = backTab["serverRanking"]
        end
        if self.m_tabView ~= nil then
          self.m_tabView:reloadData()
        end
        if table.getn(DATALIST) > 0 then
          self.m_lblTip:setString("")
        else
          -- self.m_lblTip:setString(LuaController:getLang("146382"))
            dic1:setObject(CCString:create(tostring("146382")), "1")
            self.m_lblTip:setString(LuaController:comFunc("getLang", dic1):getCString())
        end
    end
end
function KingRightsRankView:NotificationCallbackForLua(cmdname)
    -- body
    --print("KingRightsRankView:NotificationCallbackForLua")
end
function KingRightsRankView:NotificationCallbackForLuaWithParams(cmdname,object)
    -- body
    --print("KingRightsRankView:NotificationCallbackForLuaWithParams")
end

return KingRightsRankView