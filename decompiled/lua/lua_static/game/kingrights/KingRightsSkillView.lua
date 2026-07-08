local listType,rootPath

KingRightsSkillLuaView  = KingRightsSkillLuaView or {}
ccb["KingRightsSkillLuaView"] = KingRightsSkillLuaView

KingRightsSkillView = class("KingRightsSkillView",
    function()
        -- return PopupBaseView:create() 
        return PopupBaseView:comFunc("create", 0)
    end
)
KingRightsSkillView.__index = KingRightsSkillView
function KingRightsSkillView:create(path,lt)
    local view = KingRightsSkillView.new()
    if view:initView(path,lt) == true then
        return view
    end
    return nil
end
function KingRightsSkillView:initView(path,lt)
    --print("KingRightsSkillView:initView____1")
    --print(lt)
    local dic1 = CCDictionary:create()
    local pStr1 = nil
    rootPath = path
    listType = lt

    local dic0 = CCDictionary:create()
    dic0:setObject(CCBool:create(true), "1")
    dic0:setObject(CCInteger:create(0), "2")
    -- if self:init(true,0) == false then
    if self:comFunc("init", dic0):getValue() == false then
        return false
    end

    self.ctrl = require("game.kingrights.KingRightsController").getInstance()
    self.kingRightsUI = self.ctrl:getKingRightsUI()
    
    -- self:setHDPanelFlag(true)
    dic1:setObject(CCBool:create(true), "1")
    self:comFunc("setHDPanelFlag", dic1)
    loadLuaResource(rootPath .. "/resources/kingrights.plist")
    
    -- self.isPad = CCCommonUtilsForLua:isIosAndroidPad()
    self.isPad = CCCommonUtilsForLua:comFunc("isIosAndroidPad", 0):getValue()
    --print("KingRightsSkillView:initView____3")
    
    KingRightsSkillLuaView.onClickRank = function()
        self:onClickRank()
    end
    KingRightsSkillLuaView.onClickExchange = function()
        self:onClickExchange()
    end
    
    local  proxy = cc.CCBProxy:create()

    --print("KingRightsSkillView:initView____4")
    local ccbiURL = "KingRightsSkillLuaView.ccbi"
    local nodeccb = CCBReaderLoad(ccbiURL,proxy,KingRightsSkillLuaView)
    if nodeccb == nil then
        return false
    end
    --print("KingRightsSkillView:initView____5")
    if nil ~= KingRightsSkillLuaView["m_NodeBG"] then
        self.m_NodeBG = tolua.cast(KingRightsSkillLuaView["m_NodeBG"],"cc.Node")
    end
    if nil == self.m_NodeBG then
        return false
    end
    --print("KingRightsSkillView:initView____7")
    if nil ~= KingRightsSkillLuaView["m_NodeTop"] then
        self.m_NodeTop = tolua.cast(KingRightsSkillLuaView["m_NodeTop"],"cc.Node")
    end
    if nil == self.m_NodeTop then
        return false
    end
    --print("KingRightsSkillView:initView____8")
    if nil ~= KingRightsSkillLuaView["m_NodeRed"] then
        self.m_NodeRed = tolua.cast(KingRightsSkillLuaView["m_NodeRed"],"cc.Node")
    end
    if nil == self.m_NodeRed then
        return false
    end
    for i=1,3 do
      local stringName = "m_lblRedTitle"..tostring(i)
      if nil ~= KingRightsSkillLuaView[stringName] then
        self[stringName] = tolua.cast(KingRightsSkillLuaView[stringName],"cc.Label")
      end
      if nil == self[stringName] then
        return false
      end
    end
    for i=1,3 do
      local stringName = "m_lblRedDes"..tostring(i)
      if nil ~= KingRightsSkillLuaView[stringName] then
        self[stringName] = tolua.cast(KingRightsSkillLuaView[stringName],"cc.Label")
      end
      if nil == self[stringName] then
        return false
      end
    end
    if nil ~= KingRightsSkillLuaView["m_NodeBlue"] then
        self.m_NodeBlue = tolua.cast(KingRightsSkillLuaView["m_NodeBlue"],"cc.Node")
    end
    if nil == self.m_NodeBlue then
        return false
    end
    if nil ~= KingRightsSkillLuaView["m_lblTitle2"] then
        self.m_lblTitle2 = tolua.cast(KingRightsSkillLuaView["m_lblTitle2"],"cc.Label")
    end
    if nil == self.m_lblTitle2 then
        return false
    end
    if nil ~= KingRightsSkillLuaView["m_lblTitle3"] then
        self.m_lblTitle3 = tolua.cast(KingRightsSkillLuaView["m_lblTitle3"],"cc.Label")
    end
    if nil == self.m_lblTitle3 then
        return false
    end
    if nil ~= KingRightsSkillLuaView["m_lblDes1"] then
        self.m_lblDes1 = tolua.cast(KingRightsSkillLuaView["m_lblDes1"],"cc.Label")
    end
    if nil == self.m_lblDes1 then
        return false
    end
    if nil ~= KingRightsSkillLuaView["m_lblDes2"] then
        self.m_lblDes2 = tolua.cast(KingRightsSkillLuaView["m_lblDes2"],"cc.Label")
    end
    if nil == self.m_lblDes2 then
        return false
    end
    
    if nil ~= KingRightsSkillLuaView["m_lblTitle1"] then
        self.m_lblTitle1 = tolua.cast(KingRightsSkillLuaView["m_lblTitle1"],"cc.Label")
    end
    if nil == self.m_lblTitle1 then
        return false
    end
    --print("KingRightsSkillView:initView____9")
    if nil ~= KingRightsSkillLuaView["m_NodeList"] then
        self.m_NodeList = tolua.cast(KingRightsSkillLuaView["m_NodeList"],"cc.Node")
    end
    if nil == self.m_NodeList then
        return false
    end
    --print("KingRightsSkillView:initView____10")
    if nil ~= KingRightsSkillLuaView["m_nodeBtns"] then
        self.m_nodeBtns = tolua.cast(KingRightsSkillLuaView["m_nodeBtns"],"cc.Node")
    end
    if nil == self.m_nodeBtns then
        return false
    end
    if nil ~= KingRightsSkillLuaView["m_btnRank"] then
        self.m_btnRank = tolua.cast(KingRightsSkillLuaView["m_btnRank"],"cc.ControlButton")
    end
    if nil == self.m_btnRank then
        return false
    end
    if nil ~= KingRightsSkillLuaView["m_btnExchange"] then
        self.m_btnExchange = tolua.cast(KingRightsSkillLuaView["m_btnExchange"],"cc.ControlButton")
    end
    if nil == self.m_btnExchange then
        return false
    end
    
    local screenSize = cc.Director:getInstance():getIFWinSize()
    local versionDict = CCDictionary:create()
    versionDict:setObject(CCString:create(tostring("5.19.0")), "1")
    if CCCommonUtilsForLua:comFunc("checkVersion", versionDict):getValue() then
        screenSize = getWinSize()
    end
    local bgNode = cc.Node:create()
    self.m_NodeBG:addChild(bgNode)
    local contentSize = cc.size(0,0)
    local hCnt = 0
    if self.isPad == true then
        contentSize = cc.size(1536, 2048)
        changeY = screenSize.height - 2048
        hCnt = math.ceil(screenSize.height/250)
        changeY = changeY / 2.4
    else
        contentSize =  cc.size(640, 852)
        changeY = screenSize.height - 852
        hCnt = math.ceil(screenSize.height / 100)
    end 
    hCnt = hCnt + 1
    self:setContentSize(contentSize)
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
        bgNode:setPosition(-320*2.5,0-changeY-contentSize.height*0.5)
    else
        bgNode:setPosition(-320,0-changeY-contentSize.height*0.5)
    end
    local btnsH = 0
    if listType == 1 then
      btnsH = 95
    else
      btnsH = 0
    end
    
    local tabSize = self.m_NodeList:getContentSize()
    tabSize.height = tabSize.height + changeY - btnsH
    self.m_NodeList:setContentSize(tabSize)
    self.m_nodeBtns:setPositionY(self.m_nodeBtns:getPositionY() - changeY)
    --print("KingRightsSkillView:initView____46")
    -- self:addChild(nodeccb)
    self.ccbNode = nodeccb

    self.m_tabView = cc.TableView:create(tabSize)
    self.m_tabView:setDirection(cc.SCROLLVIEW_DIRECTION_VERTICAL)
    self.m_tabView:setVerticalFillOrder(cc.TABLEVIEW_FILL_TOPDOWN)
    self.m_tabView:setDelegate()
    self.m_tabView:registerScriptHandler(function(tab, idx) return self:scrollViewDidScroll(tab) end, cc.SCROLLVIEW_SCRIPT_SCROLL)
    self.m_tabView:registerScriptHandler(function(tab, idx) return self:tableCellTouched(tab,cell) end, cc.TABLECELL_TOUCHED)
    self.m_tabView:registerScriptHandler(function(tab, idx) return self:cellSizeForTable(tab,idx) end, cc.TABLECELL_SIZE_FOR_INDEX)
    self.m_tabView:registerScriptHandler(function(tab, idx) return self:tableCellAtIndex(tab,idx) end, cc.TABLECELL_SIZE_AT_INDEX)
    self.m_tabView:registerScriptHandler(function(tab, idx) return self:numberOfCellsInTableView(tab) end, cc.NUMBER_OF_CELLS_IN_TABLEVIEW)
    self.m_NodeList:addChild(self.m_tabView)
    self.m_tabView:reloadData()

    self.lastData = nil
    local function onNodeEvent(event)
        if event == "enter" then
            self:onEnter()
        elseif event == "exit" then
            self:onExit()
        end
    end
    self.ccbNode:registerScriptHandler(onNodeEvent)
    --print("KingRightsSkillView:initView____50")

    function onTouch(eventType, x, y)
        --print "KingRightsSkillView onTouch" 
        --print "eventType"
        --print (eventType) 
        if eventType == "began" then  
            return self:onTouchBegan(x, y)  
        elseif eventType == "moved" then  
            return self:onTouchMoved(x, y)  
        else  
            return self:onTouchEnded(x, y)  
        end
    end
    -- local touchif = tolua.cast(self,"CCIFTouchNode")
    -- print "touchif"
    -- print(touchif)
    -- if touchif ~= nil then
    --     -- touchif:setTouchEnabled(true)
    --     print "touchif__1"
    --     local dic3 = CCDictionary:create()
    --     print "touchif__2"
    --     dic3:setObject(CCBool:create(true), "1")
    --     print "touchif__3"
    --     print(touchif.comFunc)
    --     touchif:comFunc("setTouchEnabled", dic3)
    --     print "touchif__4"
    --     touchif:registerScriptTouchHandler(onTouch)
    -- end
    local touchNode = cc.LayerColor:create()
    self:addChild(touchNode)
    touchNode:setContentSize(nodeccb:getContentSize())
    touchNode:registerScriptTouchHandler(onTouch)
    touchNode:setTouchEnabled(true)
    touchNode:addChild(nodeccb)

    if listType == 1 then
        self.m_lblTitle2 = self.m_lblRedTitle1
        self.m_lblTitle3 = self.m_lblRedTitle2
        self.m_lblDes1 = self.m_lblRedDes1
        self.m_lblDes2 = self.m_lblRedDes2
        self.m_NodeRed:setVisible(true)
        self.m_NodeBlue:setVisible(false)
        self.m_lblTitle1:setColor(cc.c3b(220,183,62))
        -- self.m_lblTitle1:setString(LuaController:getLang("146011"))
        dic1:setObject(CCString:create(tostring("146011")), "1")
        self.m_lblTitle1:setString(LuaController:comFunc("getLang", dic1):getCString())
        self.m_nodeBtns:setVisible(true)
    elseif listType == 2 then
        self.m_NodeRed:setVisible(false)
        self.m_NodeBlue:setVisible(true)
        self.m_lblTitle1:setColor(cc.c3b(178,195,211))
        -- self.m_lblTitle1:setString(LuaController:getLang("146012"))
        dic1:setObject(CCString:create(tostring("146012")), "1")
        self.m_lblTitle1:setString(LuaController:comFunc("getLang", dic1):getCString())
        self.m_nodeBtns:setVisible(false)
    end
    -- self.m_lblRedTitle3:setString(LuaController:getLang("146377"))
    dic1:setObject(CCString:create(tostring("146377")), "1")
    self.m_lblRedTitle3:setString(LuaController:comFunc("getLang", dic1):getCString())

    -- self.m_lblTitle2:setString(LuaController:getLang("146005"))
    dic1:setObject(CCString:create(tostring("146005")), "1")
    self.m_lblTitle2:setString(LuaController:comFunc("getLang", dic1):getCString())

    -- self.m_lblTitle3:setString(LuaController:getLang("146006"))
    dic1:setObject(CCString:create(tostring("146006")), "1")
    self.m_lblTitle3:setString(LuaController:comFunc("getLang", dic1):getCString())

    --print("KingRightsSkillView:initView____51")
    -- CCCommonUtilsForLua:setButtonTitle(self.m_btnRank,LuaController:getLang("115823"))
    dic1:setObject(CCString:create(tostring("115823")), "1")
    pStr1 = LuaController:comFunc("getLang", dic1)
    dic1:setObject(self.m_btnRank, "1")
    dic1:setObject(pStr1, "2")
    CCCommonUtilsForLua:comFunc("setButtonTitle", dic1)

    -- CCCommonUtilsForLua:setButtonTitle(self.m_btnExchange,LuaController:getLang("146376"))
    dic1:setObject(CCString:create(tostring("146376")), "1")
    pStr1 = LuaController:comFunc("getLang", dic1)
    dic1:setObject(self.m_btnExchange, "1")
    dic1:setObject(pStr1, "2")
    CCCommonUtilsForLua:comFunc("setButtonTitle", dic1)
    
    return true
end
function KingRightsSkillView:onBackCMDData(ref)
    self:refreshView()
end
function KingRightsSkillView:playLabelAnimation()
  local node1 = self.m_lblDes1:getParent():getChildByTag(10001)
  if node1 ~= nil then
    node1:stopAllActions()
    node1:removeFromParent(true)
  end
  local node2 = self.m_lblDes2:getParent():getChildByTag(10002)
  if node2 ~= nil then
    node2:stopAllActions()
    node2:removeFromParent(true)
  end
  if listType == 1 then
    local node3 = self.m_lblRedDes3:getParent():getChildByTag(10003)
    if node3 ~= nil then
      node3:stopAllActions()
      node3:removeFromParent(true)
    end
  end
  local kingRightData = self.ctrl:getKingRightsData()
  local changePM = tonumber(kingRightData["pm"]) - self.lastData[1]
  local changeKM = tonumber(kingRightData["km"]) - self.lastData[2]
  local changeCon = tonumber(kingRightData["conVal"]) - self.lastData[3]
  local function setLabelPro(lbl,changeVal,tagV)
    lbl:setAnchorPoint(cc.p(1,0.5))
    lbl:setSystemFontSize(25)
    lbl:setSystemFontName("Helvetica")
    lbl:setTag(tagV)
    if changeVal > 0 then
      lbl:setString("+"..tostring(changeVal))
      lbl:setColor(cc.c3b(0,255,0))
    elseif changeVal < 0 then
      lbl:setString(tostring(changeVal))
      lbl:setColor(cc.c3b(255,0,0))
    else
      return false
    end
    return true
  end
  local pmLbl = cc.Label:create()
  if setLabelPro(pmLbl,changePM,10001) == false then
    return
  end
  local kmLbl = cc.Label:create()
  if setLabelPro(kmLbl,changeKM,10002) == false then
    return
  end
  local labelx = self.m_lblDes1:getPositionX()
  local labely = self.m_lblDes1:getPositionY()
  local labelSize = self.m_lblDes1:getContentSize()
  local labelx1 = self.m_lblDes2:getPositionX()
  local labely1 = self.m_lblDes2:getPositionY()
  local labelSize1 = self.m_lblDes2:getContentSize()
  labelx = labelx + labelSize.width + 5 + pmLbl:getContentSize().width
  labelx1 = labelx1 + labelSize1.width + 5 + kmLbl:getContentSize().width
  labelx = math.max(labelx,labelx1)
  local labelx2,labely2,labelSize2,conLbl = nil
  if listType == 1 then
    conLbl = cc.Label:create()
    if setLabelPro(conLbl,changeCon,10003) == false then
      return
    end
    labelx2 = self.m_lblRedDes3:getPositionX()
    labely2 = self.m_lblRedDes3:getPositionY()
    labelSize2 = self.m_lblRedDes3:getContentSize()
    labelx2 = labelx2 + labelSize2.width + 5 + conLbl:getContentSize().width
    labelx = math.max(labelx,labelx2)
  end
  if labelx > 620 then
    labelx = 620
  end
  pmLbl:setPosition(labelx,labely)
  self.m_lblDes1:getParent():addChild(pmLbl)
  pmLbl:runAction(cc.FadeOut:create(1.0))
  if conLbl ~= nil then
    conLbl:setPosition(labelx,labely2)
    self.m_lblRedDes3:getParent():addChild(conLbl)
    conLbl:runAction(cc.FadeOut:create(1.0))
  end
  kmLbl:setPosition(labelx,labely1)
  self.m_lblDes2:getParent():addChild(kmLbl)
  kmLbl:runAction(cc.FadeOut:create(1.0))
end
function KingRightsSkillView:refreshView()
    local kingRightData = self.ctrl:getKingRightsData()
    if not table.isNilOrEmpty(kingRightData) then
        if self.lastData ~= nil then
        	self:playLabelAnimation()
        end
        self.lastData = {}
        self.lastData[1] = tonumber(kingRightData["pm"]) 
        self.lastData[2] = tonumber(kingRightData["km"])
        self.lastData[3] = tonumber(kingRightData["conVal"])
        self.m_lblDes1:setString(CC_CMDITOA(kingRightData["pm"]))
        self.m_lblDes2:setString(CC_CMDITOA(kingRightData["km"]))
        self.m_lblRedDes3:setString(CC_CMDITOA(kingRightData["conVal"]))
    else
        self.lastData = {}
        self.lastData[1] = 0 
        self.lastData[2] = 0
        self.lastData[3] = 0
        self.m_lblDes1:setString("0")
        self.m_lblDes2:setString("0")
        self.m_lblRedDes3:setString("0")
    end
end

function KingRightsSkillView:onEnter()
    self.isClose = true
    self:setTitleName(getLang("146024"))
    self:refreshView()

    registerScriptObserver(self, self.refreshView, "kingrights.data.update")
    registerScriptObserver(self, self.refreshView, "MSG_SKILLSTATEGET_DATA")
    registerScriptObserver(self, self.refreshView, "MSG_SKILLPERSONALUSE_BACK")
end

function KingRightsSkillView:onExit()
    if self.isClose == false then
       return
    end
    local chechV = "2.0.13"
    local dic1 = CCDictionary:create()
    dic1:setObject(CCString:create(tostring(chechV)), "1")
    if CCCommonUtilsForLua:comFunc("checkVersion", dic1):getValue() == true then
    -- if CCCommonUtilsForLua:checkVersion(chechV) == true then
        local targetPlatform = cc.Application:getInstance():getTargetPlatform()
        if (3 == targetPlatform) then
            releaseLuaResourceForAndroid(rootPath .. "/resources/" , "kingrights")
        else
            releaseLuaResource(rootPath .. "/resources/kingrights")
        end
    end

    unregisterScriptObserver(self, "kingrights.data.update")
    unregisterScriptObserver(self, "MSG_SKILLSTATEGET_DATA")
    unregisterScriptObserver(self, "MSG_SKILLPERSONALUSE_BACK")

    if nil ~= self.ccbNode then
        self.ccbNode:unregisterScriptHandler()
    end
end

function KingRightsSkillView:scrollViewDidScroll(view)

end

function KingRightsSkillView:tableCellTouched(tab,cell)
    -- print("ActivityExcView__cell touched at index: " .. cell:getIdx())
end

function KingRightsSkillView:cellSizeForTable(tab,idx) 
    return 640, 160
end

function KingRightsSkillView:tableCellAtIndex(tab, idx)
    if self.kingRightsUI[1] == nil then
        return nil
    end
    local totalCnt =  0
    if self.kingRightsUI[1][listType] == nil then
        return nil
    else
        totalCnt = table.getn(self.kingRightsUI[1][listType])
    end
    if idx >= totalCnt then
        return nil
    end
    local cell = tab:dequeueCell()
    if cell ~= nil then 
        local node = cell:getChildByTag(100)
        if node ~= nil then
            node:setData(1,listType,idx+1)
        end
    else
        local node = Drequire('game.kingrights.KingRightsCell'):create(rootPath,1,listType,idx+1)
        if node ~= nil then
            node:setTag(100)
            cell = cc.TableViewCell:new()
            cell:addChild(node)
        end
    end
    return cell
end

function KingRightsSkillView:numberOfCellsInTableView(tab)
    if self.kingRightsUI[1] == nil then
        return 0
    end
    local dataSize =  0
    if self.kingRightsUI[1][listType] == nil then
        return 0
    else
        dataSize = table.getn(self.kingRightsUI[1][listType])
    end
    --print("KingRightsSkillView:numberOfCellsInKINGRIGHTS_DATA_size " , tostring(dataSize))
    return dataSize
end
function KingRightsSkillView:onTouchBegan(x, y)
    self.touchPos = cc.p(x,y)
    return true
end
function KingRightsSkillView:onTouchMoved(x, y)
end
function KingRightsSkillView:touchTableCell(x,y)
    if self.m_tabView ~= nil then
        local container = self.m_tabView:getContainer()
        if container ~= nil then
            local cList = container:getChildren()
            for k,v in pairs(cList) do
                local tableCell = tolua.cast(v,"cc.TableViewCell")
                if tableCell ~= nil then
                    local cellView = tableCell:getChildByTag(100)
                    if cellView ~= nil then
                        local tIn = cellView:touchInside(x,y)
                        if tIn == true then
                            local skillid = cellView:getSkillID()
                            --print("KingRightsSkillView:touchTableCell___touchInside",skillid)
                            return skillid
                        end
                    end
                end
            end
        end
    end
    --print("KingRightsSkillView:touchTableCell___touchOutside")
    return "0"
end
function KingRightsSkillView:onTouchEnded(x, y)
    --print "KingRightsSkillView:onTouchEnded began"
    if cc.pGetDistance(self.touchPos,cc.p(x,y)) > 50 then
        --print("KingRightsSkillView:onTouchEnded____is move")
        return
    end
    
    local skillid = self:touchTableCell(x,y)
    if self:showTip(skillid,x,y) == true then
        return
    end
    --print("KingRightsView:onTouchEnded")
end
function KingRightsSkillView:showTip(skillid,x,y)
    -- body
    --print "KingRightsSkillView:showTip"
    local dic1 = CCDictionary:create()
    if skillid == "0" then
        return false
    end
    if listType == 1 then
        local view = Drequire('game.kingrights.KingRightsIconTipView'):create(rootPath,skillid)
        if view ~= nil then
            -- PopupViewController:getInstance():addPopupView(view)
            dic1:setObject(view, "1")
            PopupViewController:comFunc("addPopupView", dic1)
        end
    else
        local view = Drequire('game.kingrights.KingRightsNewTipView'):create(rootPath,skillid)
        if view ~= nil then
            -- PopupViewController:getInstance():addPopupView(view)
            dic1:setObject(view, "1")
            PopupViewController:comFunc("addPopupView", dic1)
        end
    end
    return true
end
function KingRightsSkillView:onClickRank()
    self.isClose = false
    local view = Drequire('game.kingrights.KingRightsRankView'):create(rootPath,1)
    if view ~= nil then
        -- PopupViewController:getInstance():addPopupInView(view)
        local dic1 = CCDictionary:create()
        dic1:setObject(view, "1")
        PopupViewController:comFunc("addPopupInView", dic1)
    end
end
function KingRightsSkillView:onClickExchange()
  local chechV = "2.0.12"
  local canUseNewFly = false
  -- if CCCommonUtilsForLua:checkVersion(chechV) == true then
  local dic1 = CCDictionary:create()
  local pStr1 = nil
  dic1:setObject(CCString:create(tostring(chechV)), "1")
  if CCCommonUtilsForLua:comFunc("checkVersion", dic1):getValue() == true then
    canUseNewFly = true
  end
  local isOpen = true
  if isOpen == true then
    local needV = "2.0.16"
    -- if CCCommonUtilsForLua:checkVersion(needV) == false then
    dic1:setObject(CCString:create(tostring(needV)), "1")
    if CCCommonUtilsForLua:comFunc("checkVersion", dic1):getValue() == false then
      isOpen = false
    end
  end
  if isOpen == false then
    if canUseNewFly == false then
      -- LuaController:flyHint("","",LuaController:getLang("E100008"))
      dic1:setObject(CCString:create(tostring("E100008")), "1")
      pStr1 = LuaController:comFunc("getLang", dic1)
      dic1:setObject(CCString:create(tostring("")), "1")
      dic1:setObject(CCString:create(tostring("")), "2")
      dic1:setObject(pStr1, "3")
      LuaController:comFunc("flyHint", dic1)
    else
      -- LuaController:flyHint("","",LuaController:getLang("E100008"),0.5)
      dic1:setObject(CCString:create(tostring("E100008")), "1")
      pStr1 = LuaController:comFunc("getLang", dic1)
      dic1:setObject(CCString:create(tostring("")), "1")
      dic1:setObject(CCString:create(tostring("")), "2")
      dic1:setObject(pStr1, "3")
      dic1:setObject(CCFloat:create(0.5), "4")
      LuaController:comFunc("flyHint", dic1)
    end
  else
    self.isClose = false
     local view = Drequire('game.kingrights.KingRightsExchangeView'):create()
    --local view = TemporaryViewNoticController:comFunc("KingRightsExchangeView:create", 0)
    if view ~= nil then
      PopupViewController:addPopupInView(view)
    --   local dic2 = CCDictionary:create()
    --   dic2:setObject(view, "1")
    --   PopupViewController:comFunc("addPopupInView", dic2)
    end
  end
end

return KingRightsSkillView