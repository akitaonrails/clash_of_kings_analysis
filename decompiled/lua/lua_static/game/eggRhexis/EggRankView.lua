local MSG_BUY_CELL = "msg.buy.cell"
local MSG_TOOL_CHANGE = "msg.tool.change"
local MSG_REFREASH_DRAGONTOOL_DATA = "msg_refreash_dragontool_data"
local MSG_BUY_CONFIRM_OK_WITHOUT_TWEEN = "buy.confirm.ok.without.tween"
EggRankView = class("EggRankView", function()
        return PopupBaseView:create()
    end
)
EggRankView.__index = EggRankView

local EggBoxRankCellSize = cc.size(640,110)
local EggBoxRankCellHDSize = CCSize(1476, 290)
local cellButtonNumPosY = 22
local myActivityId = ""
local isHideName = 1
local infoListPosY = 0
local TOP_HEIGHT_HD = 154
local infoListContentDeltaHeight = 120
local infoListContentSizeHeight = 0

------------------------------------------ EggBoxRankCell Start --------------------------------------------
local EggBoxRankCell = class("EggBoxRankCell", function()
    return cc.Layer:create()
end)

function EggBoxRankCell:create(i,dataList)
    local ret = EggBoxRankCell.new()
    if ret:init(i,dataList) == false then
        return nil
    end
    return ret
end

function EggBoxRankCell:init(i,dataList)
    --初始化界面
    --MyPrint("EggBoxRankCell init start")
    local proxy = cc.CCBProxy:create()
    local ccbiURL = ""
    ccbiURL = "ccbi/GoldBoxRankCellForLua.ccbi"

    local nodeccb = CCBReaderLoad(ccbiURL,proxy, self)
    if nodeccb == nil then
        --MyPrint("EggBoxRankCell loadccb error")
        return false
    end

    self:setContentSize(nodeccb:getContentSize())
    self:addChild(nodeccb)

    local function onNodeEvent(event)
        if event == "enter" then
            self:onEnter()
        elseif event == "exit" then
            self:onExit()
        end
    end
    self.ccbNode = nodeccb
    self.ccbNode:registerScriptHandler(onNodeEvent)

    function onTouch(eventType, x, y)  
        if eventType == "began" then  
            return self:onTouchBegan(x, y)  
        elseif eventType == "moved" then  
            return self:onTouchMoved(x, y)  
        else  
            return self:onTouchEnded(x, y)  
        end
    end
    self:setTouchEnabled(true)
    self:registerScriptTouchHandler(onTouch)

    self.m_index = i 
    self.m_dataList = dataList
    self:refreshCell()

    return true
end

function EggBoxRankCell:onTouchBegan(x, y)
    
end

function EggBoxRankCell:onTouchMoved(x, y)
end

function EggBoxRankCell:onTouchEnded(x, y)
end

function EggBoxRankCell:refreshCell()
    --MyPrint("EggBoxRankCell setData start")
    self.m_sprBG1:setVisible(false)
    self.m_sprBG2:setVisible(false)
    self.m_sprBG3:setVisible(false)
    self.m_sprBG4:setVisible(false)
    if self.m_index == 1 then
        self.m_numspr2:setVisible(false)
        self.m_numspr3:setVisible(false)
        self.m_sprBG1:setVisible(true)
    elseif self.m_index == 2 then
        self.m_numspr1:setVisible(false)
        self.m_numspr3:setVisible(false)
        self.m_sprBG2:setVisible(true)
    elseif self.m_index == 3 then
        self.m_numspr2:setVisible(false)
        self.m_numspr1:setVisible(false)
        self.m_sprBG3:setVisible(true)
    else
        self.m_numspr2:setVisible(false)
        self.m_numspr1:setVisible(false) 
        self.m_numspr3:setVisible(false)        
    end
    if tostring(GlobalData:call("shared"):getProperty("playerInfo"):getProperty("uid")) == tostring(self.m_dataList.uid) then -- 是自己
        self.m_sprBG4:setVisible(true)
		--没有隐藏名字的功能，删除掉相关代码
            self.m_text1:setString(self.m_dataList.name)
            -- self.m_text2:setString(getLang("111895",self.m_dataList.socre))
        --end
    elseif self.m_dataList.hideKing then

            self.m_text1:setString(self.m_dataList.name)
            -- self.m_text2:setString(getLang("111895",self.m_dataList.socre))
        --end
    end
    self.m_text1:setString(self.m_dataList.name)
    self.m_text3:setString(self.m_dataList.socre)
    -- self.m_text2:setString(self.m_dataList.val)
end

function EggBoxRankCell:onEnter()
end

function EggBoxRankCell:onExit()
end
------------------------------------------ EggBoxRankCell End --------------------------------------------

------------------------------------------ EggRankRewardCell Start --------------------------------------------
local EggRankRewardCell = class("EggRankRewardCell", function()
    return cc.Layer:create()
end)

function EggRankRewardCell:create()
    local ret = EggRankRewardCell.new()
    if ret:init() == false then
        return nil
    end
    return ret
end

function EggRankRewardCell:init()
    --初始化界面
    --MyPrint("EggRankRewardCell init start")
    local proxy = cc.CCBProxy:create()
    local ccbiURL = ""
    ccbiURL = "ccbi/GoldBoxRankRewardCellForLua.ccbi"

    local nodeccb = CCBReaderLoad(ccbiURL,proxy, self)
    if nodeccb == nil then
        --MyPrint("EggRankRewardCell loadccb error")
        return false
    end

    self:setContentSize(nodeccb:getContentSize())
    local layer = cc.LayerColor:create(cc.c4b(0, 0, 0, 255))
    --MyPrint("cjy self.node_rankAD:getContentSize() ",self.node_rankAD:getContentSize().width,self.node_rankAD:getContentSize().height)
    layer:setContentSize(self.node_rankAD:getContentSize())
    self:addChild(layer)
    self:addChild(nodeccb)

    local function onNodeEvent(event)
        if event == "enter" then
            self:onEnter()
        elseif event == "exit" then
            self:onExit()
        end
    end
    self.ccbNode = nodeccb
    self.ccbNode:registerScriptHandler(onNodeEvent)

    function onTouch(eventType, x, y)  
        if eventType == "began" then  
            return self:onTouchBegan(x, y)  
        elseif eventType == "moved" then  
            return self:onTouchMoved(x, y)  
        else  
            return self:onTouchEnded(x, y)  
        end
    end
    self:setTouchEnabled(true)
    self:registerScriptTouchHandler(onTouch)

    CCCommonUtilsForLua:setButtonTitle(self.btn_reward,getLang("115331"))  -- 查看详情

    local adtype_dialog = CCCommonUtilsForLua:getPropById("9051001", "adtype_dialog")
    if not adtype_dialog or adtype_dialog == "" then
        adtype_dialog = "175430"
    end
	
	self.txt_reward1:setString(getLang(adtype_dialog))   -- 175430=欢乐砸金蛋，奖励赚不停！
	
	local adtype_info = CCCommonUtilsForLua:getPropById("9051001", "adtype_info")
	if adtype_info ~= nil then
		local showdata = string.split(adtype_info, ";");
		if type(showdata) == "table" and #showdata >= 2 then	
			self.txt_reward2:setString(getLang(showdata[1]))   -- 175431=限量皮肤、限量道具尽在欢乐砸金蛋！
			self.txt_reward3:setString(getLang(showdata[2]))   -- 175432=海量奖励，丰富排名，大奖拿不停！
		end
	else
		self.txt_reward2:setString(getLang("175431"))   -- 175431=限量皮肤、限量道具尽在欢乐砸金蛋！
		self.txt_reward3:setString(getLang("175432"))   -- 175432=海量奖励，丰富排名，大奖拿不停！
	end

    --dynamic pic
    local resname = ""
    --MyPrint("cjy myActivityId ",myActivityId)
    local obj = ActivityController:call("getInstance"):call("getActObj", tostring(myActivityId))
    if obj and obj:getDyResName()  then
        resname = obj:getDyResName()
        if DynamicResourceController2:call("checkDynamicResource", resname) then
            local adType = tonumber(CCCommonUtilsForLua:getPropById("9051001", "adType"))
            if adType then
                CCLoadSprite:call("loadDynamicResourceByName", "57175_face_"..adType)
                local adName = myActivityId .. "_ad_"..adType..".png"
                local adSprSF = CCLoadSprite:call("getSF", adName)
                local adSpr = cc.Sprite:createWithSpriteFrame(adSprSF)
                if adSpr then
                    self.node_rankDynamic:removeAllChildren()
                    self.node_rankDynamic:addChild(adSpr)
                    adSpr:setAnchorPoint(cc.p(0,1))
                    self.spr_rewardPic:setVisible(false)
                end
            end
        end
    end
    local function addSKNode(faceInfo, node)
        local tbl = string.split(faceInfo, ",")
        if tbl[1] ~= "" then
            local avatarShow = Drequire("game.avatar.AvatarFaceShowView").new(tbl[1])
            node:addChild(avatarShow)
            if tbl[2] then
                avatarShow:setPositionX(tonumber(tbl[2]))
            end
            if tbl[3] then
                avatarShow:setPositionY(tonumber(tbl[3]))
            end
            if tbl[4] then
                avatarShow:setScale(tonumber(tbl[4]))
            end
        end
    end

    local str = CCCommonUtilsForLua:getPropById("9051001", "adShow")

    local showNode = cc.Node:create()
    self.node_rankAD:addChild(showNode)
    showNode:setPosition(cc.p(0, 970 - 570))
    local tmp = string.split(str, "|")
    for i, faceInfo in pairs(tmp) do
        if faceInfo ~= "" then
            addSKNode(faceInfo, showNode)
        end
    end

    return true
end
function EggRankRewardCell:onClickReward()
    local lua_path = "game.eggRhexis.EggTipsView"

    package.loaded[lua_path] = nil
    local view = require(lua_path):create()
    PopupViewController:addPopupView(view)
    
end
function EggRankRewardCell:onTouchBegan(x, y)
    
end

function EggRankRewardCell:onTouchMoved(x, y)
end

function EggRankRewardCell:onTouchEnded(x, y)
end

function EggRankRewardCell:onEnter()
end

function EggRankRewardCell:onExit()
end
------------------------------------------ EggRankRewardCell End --------------------------------------------

------------------------------------------ GoldBoxRankView Start --------------------------------------------

function EggRankView:create(activityId)
    local view = EggRankView.new()
    if view:initView(activityId) == false then
        return nil
    end
    return view
end

function EggRankView:initView(activityId)
    if self:init(true) == false then
        --MyPrint("AllianceRankView init error")
        return false
    end
    self.m_rankList = {nil,nil,nil} 
    self.m_type = type
    myActivityId = activityId
    self:setIsHDPanel(true)
    CCLoadSprite:call("doResourceByCommonIndex", 7, true)
    CCLoadSprite:call("doResourceByCommonIndex", 205, true)

    --读取ccbi
    local proxy = cc.CCBProxy:create()
    local ccbiURL = "ccbi/GoldBoxRankViewForLua.ccbi"
    local nodeccb = CCBReaderLoad(ccbiURL, proxy, self)

    self.node_rankTitle2:setPositionY(150)
    self.m_bgtop:setScaleY(0.5)
    self.m_infoList:setPositionY(-373)

    if nodeccb == nil then
        MyPrint("GoldBoxRankView loadccb error")
        return false
    else
        MyPrint("GoldBoxRankView loadccb done")
    end
    local layer = cc.LayerColor:create(cc.c4b(0, 0, 0, 255))
    self:addChild(layer)
    self.ccbNode = nodeccb
    self:addChild(nodeccb)

    if CCCommonUtilsForLua:isIosAndroidPad() then
        self.ccbNode:setScale(2.4)
        local realSize = cc.Director:getInstance():getIFWinSize()
        self.ccbNode:setPosition((realSize.width-640)*0.5, (realSize.height-852)*0.5)
        nodeccb:setAnchorPoint(0.5, 1)
        self:setContentSize(realSize)
    else
        self:setContentSize(self.ccbNode:getContentSize())
    end

    local extH = self:getExtendHeight()
    local oldBgHeight = self.m_buildBG:getContentSize().height
    self:changeBGHeight(self.m_buildBG)
    local newBgHeight = self.m_buildBG:getContentSize().height
    local addHeight = newBgHeight - oldBgHeight
    local winSize = cc.Director:sharedDirector():getIFWinSize()
    if CCCommonUtilsForLua:isIosAndroidPad() then
        addHeight = (winSize.height - 2048) / 2.4
        newBgHeight = winSize.height - TOP_HEIGHT_HD
        newBgHeight = newBgHeight / 2.4
    end
    local oldWidth = self.m_infoList:getContentSize().width
    local oldHeight = self.m_infoList:getContentSize().height
    self.m_infoList:setPositionY(self.m_infoList:getPositionY()-addHeight)
    infoListPosY = self.m_infoList:getPositionY()
    self.m_infoList:setContentSize(cc.size(oldWidth, oldHeight+addHeight))
    infoListContentSizeHeight = self.m_infoList:getContentSize().height
    layer:setPositionY(layer:getPositionY() - addHeight)

    local scrollView3 = cc.ScrollView:create()
    if scrollView3 ~= nil then
        scrollView3:setViewSize(self.m_infoList:getContentSize())
        scrollView3:setPosition(cc.p(0,0))
        scrollView3:setScale(1.0)
        scrollView3:ignoreAnchorPointForPosition(true)
        scrollView3:setDirection(cc.SCROLLVIEW_DIRECTION_VERTICAL)
        self.m_infoList:addChild(scrollView3);
        local cH = self.m_infoList:getContentSize().height
        local height = 980
        local mainNode = cc.Node:create();
        local cell = nil            
        cell = EggRankRewardCell:create()
        mainNode:addChild(cell)
        cell:setContentSize(cc.size(640,height))
        cell:setPosition(cc.p(0, -height ))
        scrollView3:addChild(mainNode);
        mainNode:setPosition(cc.p(0, height))
        scrollView3:setContentSize(CCSize(self.m_infoList:getContentSize().width,height))
        scrollView3:setContentOffset(CCPoint(0, cH - height))

    end
    self.scrollView3 = scrollView3

    self.m_tableView = {}

    local BGcount = (newBgHeight-80)/100+1-1
    for i = 0, BGcount - 1, 1 do
        local pic = CCLoadSprite:call("createSprite", "technology_09.png")
        self.m_totalNode:addChild(pic)
        pic:setPositionY(219-(i+1)*100)
    end
    self.m_waiteNode = cc.Node:create()
    self.m_waiteNode:setContentSize(winSize)
    self.m_waiteNode:setPosition(cc.p(0, -extH))
    self:addChild(self.m_waiteNode)
    self.m_waitInterface = nil

    local function onNodeEvent(event)
        if event == "enter" then
            self:onEnter()
        elseif event == "exit" then
            self:onExit()
        end
    end
    self.ccbNode:registerScriptHandler(onNodeEvent)
    function onTouch(eventType, x, y)  
        if eventType == "began" then  
            return self:onTouchBegan(x, y)  
        elseif eventType == "moved" then  
            return self:onTouchMoved(x, y)  
        else  
            return self:onTouchEnded(x, y)  
        end
    end
    local touchif = tolua.cast(self,"cc.CCIFTouchNode")
    if touchif ~= nil then
        local dic1 = CCDictionary:create()
        dic1:setObject(CCBool:create(true),"1")
        touchif:comFunc("setTouchEnabled", dic1)
        touchif:registerScriptTouchHandler(onTouch)
    end

    self = tolua.cast(self,"PopupBaseView")
    self.m_deltTime = 0
    self.m_nowRankIndex = 1
    self.m_colorLight = cc.c3b(104,88,73)
    self.m_colorDark  = cc.c3b(255,206,87)
    self.txt_rankBtn1:setString(getLang("175430"))	--175430=欢乐砸蛋排行榜
    self.txt_rankBtn2:setString(getLang("175431"))	--175431=本服排行榜
    self.txt_rankBtn3:setString(getLang("175432"))	--175432=全服排行榜
    -- self.m_rankTitle:setString(getLang("140485"))	--140485=活动倒计时:
    self.m_textTitle1:setString("")
    self.m_textTitle2:setString("")
    self:setTitleName(getLang("150289"))
	self.m_btnTips:setVisible(true)
	--欢乐砸蛋不显示这东西
   
    return true
end

function EggRankView:setSelfRankLabel(  )
    self.m_rankConstruction:setVisible(true);
    self.m_rankConstruction:setString(_lang_1("171029",self.m_ranking_show))
end

function EggRankView:update( dt )
    self.m_deltTime = self.m_deltTime - 1
    if self.m_deltTime < 0 then
        self.m_deltTime = 0
    end
    -- self.m_timeLeftText:setString(format_time(self.m_deltTime))--倒计时
end
function EggRankView:onEnter()
    UIComponent:call("showPopupView", 1)
    local function onRefresh( ref )
        local tbl = dictToLuaTable(ref)
        self.rankDataList = tbl
        if self.serverRanking == nil and self.rankDataList.selfRanking ~= nil then 
            self.serverRanking = self.rankDataList.selfRanking
        end
        self:onNewRefresh(tbl, self.m_nowRankIndex)
        self:onClickRankBtn2()

    end 
    local t = tolua.cast(self, "cc.Node")
    local handler = t:registerHandler(onRefresh)


    local function onRefreshAll( ref )

        local tbl = dictToLuaTable(ref)
        dump(tbl, "onRefreshAll" )
        self.rankAlltb = tbl
        self:onNewRefresh(tbl, self.m_nowRankIndex)
        self:setAllRanIndex()
        self:onClickRankBtn3() 
    end 
    local t2 = tolua.cast(self, "cc.Node")
    local handler2 = t2:registerHandler(onRefreshAll)

    CCSafeNotificationCenter:registerScriptObserver(self, handler, "MSG_GET_EGG_RANK_LIST")
    CCSafeNotificationCenter:registerScriptObserver(self, handler2, "MSG_GET_EGG_RANK_LIST_ALL")

    self.m_entryId = self:getScheduler():scheduleScriptFunc(function(dt) self:update(dt) end, 1, false)
    self:onClickRankBtn1()
end

function EggRankView:setAllRanIndex()
    self.m_allRankIndex = "999"
    if self.rankAlltb == nil or self.rankAlltb.allRank == nil then 
        return 
    end 
    local myUuid = GlobalDataCtr.getUuid()
    for k,v in pairs(self.rankAlltb.allRank ) do 
        if tostring(v.uid) ==tostring( myUuid ) then 
            self.m_allRankIndex = tostring(k)
            return 
        end
    end

end

function EggRankView:onExit()
    CCSafeNotificationCenter:unregisterScriptObserver(self, "MSG_GET_EGG_RANK_LIST")  
    CCSafeNotificationCenter:unregisterScriptObserver(self, "MSG_GET_EGG_RANK_LIST_ALL")    
    if self.m_entryId ~= nil then
        self:getScheduler():unscheduleScriptEntry(self.m_entryId)
        self.m_entryId = nil
    end
end

function EggRankView:onTouchBegan(x, y)
    return false
end

function EggRankView:onTouchMoved(x, y)
end

function EggRankView:onTouchEnded(x, y)

end

-------------------------------------------- rankItemCell Start --------------------------------------------
local rankItemCell = class("rankItemCell", function()
    return CCTableViewCell:new()
end)
local rankItemCellSize = CCSize(640, 110)
function rankItemCell:create(param)
    --初始化界面
    self:setContentSize(rankItemCellSize)
    self:refresh(param)
    return self
end

function rankItemCell:refresh(param)
    self.itemData = param.itemData
    self.m_index = param.index
    self:removeAllChildren()
    local cell = EggBoxRankCell:create(self.m_index, self.itemData)
    self:addChild(cell)
end

-------------------------------------------- rankItemCell End --------------------------------------------

function EggRankView:initDataTable(rankType)
    if self.m_tableView[rankType] then
        self.m_tableView[rankType]:reloadData()
    else
        local listViewSize = cc.size(self.m_infoList:getContentSize().width,infoListContentSizeHeight - infoListContentDeltaHeight)

        local function createFunc(index)
            local item = rankItemCell.new()
            return item:create({
                itemData = self.m_rankList[rankType][index + 1],
                index = index + 1,
            })
        end

        local function refreshFunc(cell, index)
            cell:refresh({
                itemData = self.m_rankList[rankType][index + 1],
                index = index + 1,
                })
        end

        local function _numFunc()
            MyPrint("rankType - ",rankType)
            return #self.m_rankList[rankType]
        end

        self.m_tableView[rankType] = require("game.utility.TableViewExt").new({
            size        = listViewSize,
            direction   = kCCScrollViewDirectionVertical,
            createFunc  = createFunc,
            refreshFunc = refreshFunc,
            numFunc     = _numFunc,
            cellSize    = rankItemCellSize,
        })
        self.m_infoList:addChild(self.m_tableView[rankType])
    end
end

function EggRankView:onNewRefresh(tbl, rankIndex)
	
	--隐藏掉"隐藏姓名"的功能
	self.txt_hideName:setVisible(false);
	-- self.txt_hideName:setEnabled(false);
	self.node_hideNameBtn:setVisible(false)
    -- 整理下数据结构
    if tbl.serverRanking  ~= nil then 
        self.m_rankList[1] = tbl.serverRanking 
    end 
    dump(tbl.allRank,"EggRankView tbl.allRank")
    if tbl.allRank ~= nil then 
        self.m_rankList[2] = tbl.allRank 
    end

    if rankIndex == 2 then
        self:initDataTable(1)
    elseif rankIndex == 3 then
        self:initDataTable(2)
    end

    if self.m_nowRankIndex == 1 then
        self.m_rankShowTitle:setString("")
    elseif self.m_nowRankIndex == 2 then
        if #tbl.serverRanking > 0 then
            if tbl.myLrank == "-1" then
                self.m_rankShowTitle:setString("Rank:999+")
            else
                -- self.m_rankShowTitle:setString("Rank:"..tbl.myLrank)
            end
        else
            self.m_rankShowTitle:setString("")
        end
    elseif self.m_nowRankIndex == 3 then
        if #tbl.allRank > 0 then
            if tbl.myGRank == "-1" then
                self.m_rankShowTitle:setString("Rank:999+")
            else
                -- self.m_rankShowTitle:setString("Rank:"..tbl.myGRank)
            end
        else
            self.m_rankShowTitle:setString("")
        end
    end
end

function EggRankView:onClickRankBtn1(  )    
    -- self.m_rankTitle:setString(getLang("140485"))
    self.m_infoList:setContentSize(cc.size(self.m_infoList:getContentSize().width, infoListContentSizeHeight ))
    self.m_rankBtn1:setEnabled(false)
    self.m_rankBtn2:setEnabled(true)
    self.m_rankBtn3:setEnabled(true)
    self.txt_rankBtn1:setColor(self.m_colorDark)
    self.txt_rankBtn2:setColor(self.m_colorLight)
    self.txt_rankBtn3:setColor(self.m_colorLight)
    self.scrollView3:setPositionX(0)

    for i = 1, 2 do
        if self.m_tableView[i] then
            self.m_tableView[i]:setVisible(false)
        end
    end
    self.m_nowRankIndex = 1
    if self.m_time1 ~= nil then
        self.m_deltTime = tonumber(self.m_time1) - tonumber(LuaController:call("getTimeStamp"))
        self:update(nil)
    end

    self.m_textTitle1:setString(getLang(""))
    self.m_textTitle2:setString(getLang(""))
    self.node_hideNameBtn:setVisible(false)
    self.node_rankTitle2:setVisible(false)
    self.m_rankShowTitle:setString("")
end

function EggRankView:onClickRankBtn2(  )

    -- self.m_rankTitle:setString(getLang("133073"))
    -- self.m_infoList:setPositionY(infoListPosY - infoListContentDeltaHeight)
    self.m_infoList:setContentSize(cc.size(self.m_infoList:getContentSize().width,infoListContentSizeHeight - infoListContentDeltaHeight))
    self.m_rankBtn1:setEnabled(true)
    self.m_rankBtn2:setEnabled(false)
    self.m_rankBtn3:setEnabled(true)
    self.txt_rankBtn1:setColor(self.m_colorLight)
    self.txt_rankBtn2:setColor(self.m_colorDark)
    self.txt_rankBtn3:setColor(self.m_colorLight)
    self.scrollView3:setPositionX(9999)

    self.m_nowRankIndex = 2
    if self.m_time2 ~= nil then
        self.m_deltTime = tonumber(self.m_time2) - tonumber(LuaController:call("getTimeStamp"))
        self:update(nil)
    end
    self.m_textTitle1:setString(getLang("165222"))
    self.m_textTitle2:setString(getLang("165223"))
    self.node_hideNameBtn:setVisible(false)
    self.node_rankTitle2:setVisible(true)
    -- self:onRefresh(self.rankDataList,false)

    if self.m_tableView[1] then
        self.m_tableView[1]:setVisible(true)
    end
    if self.m_tableView[2] then
        self.m_tableView[2]:setVisible(false)
    end
     -- self:onNewRefresh(self.rankDataList, 2)
    if self.m_rankList[1] == nil then 
    local cmd = require("game.command.EggRankListCmd"):create(8)
    cmd:send()
    return 
    end
    self.m_ranking_show = self.serverRanking
    self:setSelfRankLabel()
end
function EggRankView:onClickRankBtn3(  )
    self.node_hideNameBtn:setVisible(true)
    self.m_infoList:setContentSize(cc.size(self.m_infoList:getContentSize().width,infoListContentSizeHeight - infoListContentDeltaHeight))
    
    self.m_rankBtn1:setEnabled(true)
    self.m_rankBtn2:setEnabled(true)
    self.m_rankBtn3:setEnabled(false)
    self.txt_rankBtn1:setColor(self.m_colorLight)
    self.txt_rankBtn2:setColor(self.m_colorLight)
    self.txt_rankBtn3:setColor(self.m_colorDark)
    self.scrollView3:setPositionX(9999)
    self.m_nowRankIndex = 3
    self.m_textTitle1:setString(getLang("165222"))
    self.m_textTitle2:setString(getLang("165223"))
    if self.m_time3 ~= nil then
        self.m_deltTime = tonumber(self.m_time3) - tonumber(LuaController:call("getTimeStamp"))
    end
    self.node_hideNameBtn:setVisible(false)
    self.node_rankTitle2:setVisible(true)
    if self.m_tableView[1] then
        self.m_tableView[1]:setVisible(false)
    end
    if self.m_tableView[2] then
        self.m_tableView[2]:setVisible(true)
    end
    if (self.m_rankList[2] == nil ) then 
        local cmd = require("game.command.EggRankListCmd"):create(9)
        cmd:send()
        return 
    end
    self.m_ranking_show = self.m_allRankIndex
    self:setSelfRankLabel()

end

function EggRankView:onTipBtnClick(pSender,event )
     FaqHelper:call("getInstance"):call("showSingleFAQ", "45267")
end
function EggRankView:onclickHide(  )
    local cmd = GoldBoxRankHideCmd:create()
    cmd:send()
end
return EggRankView

