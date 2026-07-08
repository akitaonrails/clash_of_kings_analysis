--@author: fubin
--@date: 2017-2-27

local gd = GlobalData:call("shared")
local ccud = cc.UserDefault:getInstance()
local innerSettingCmd = Drequire("game.command.InnerSettingCmd")

local InnerSettingType =
{
    ISetting_Sound = 0,
    ISetting_TaskTips = 1,
    ISetting_Equip = 2,
    ISetting_Download = 3,
    ISetting_DaltonStyle = 4,
    ISetting_ScrollEquip = 5,
    ISetting_CastleSkin = 6,
    ISetting_DBFileClean = 7,
    ISetting_AllianceDaily = 8,
    ISetting_HideMedal = 9,
    ISetting_CastleClickPriority = 10,
    ISetting_Max = 11,
    ISetting_PrincessTalk = 12,
    ISetting_DailyActiveBoxTip = 13,
    ISetting_SVIP_RECEIVE = 14,
    ISetting_MarchPos = 15,
    ISetting_3GDown = 16, --用流量时是否下载高清的资源
    ISetting_AdvancedDisplay = 17, --高级显示设置:世界3D效果等
    ISetting_OfficerPicSmall = 18, -- 设置世界上的官职图标和特效是否缩小显示
    ISetting_ChatCountryBanner = 19, -- 设置自己国家国旗在聊天显示
    ISetting_CityName = 20, -- 设置自己国家国旗在聊天显示
    ISetting_RedPacket = 21, -- 设置活动开启时购买礼包是否分享红包
    ISetting_Artillery = 22, -- 设置攻击时是否显示轰炸按钮
    ISetting_Share = 23,     -- 设置分享功能按钮
    ISetting_MultySpeed = 24,     -- 加速道具快捷使用
    Isetting_WhiteList = 25,    --设置白名单
    ISetting_Gyroscope = 26, -- 星盘陀螺仪
    Isetting_KingNotification = 27, --国王上线通知
    Isetting_Transition = 28, -- 是否使用特殊转场效果
    Isetting_AllianceMark = 29, --世界地图联盟标记快捷指示
    ISetting_Particle = 30, -- 粒子效果开关
    ISetting_LowFPS = 31, -- 省电模式（低FPS）开关
    ISetting_StrongholdMsg = 32, -- 据点相关消息（新联盟据点等）
    ISetting_ByConfigData = 100,      -- 走配置类型
}


local InnerSettingView = class("InnerSettingView", function() return PopupBaseView:call("create") end)
InnerSettingView.__index = InnerSettingView

local InnerCell = class("InnerCell",
    function()
        return cc.Layer:create() --cc.TableViewCell:create()
    end
)


--fields
InnerSettingView.m_data = nil

--functions
function InnerSettingView:create(showSettingType) --view|int
    local view = InnerSettingView.new(showSettingType)
    if view:initView() == false then
        return nil
    end
    return view
end

function InnerSettingView:ctor(showSettingType)
    self.showSettingType = showSettingType
end

function InnerSettingView:initView()
    if self:init(true) == false then
        -- print("InnerSettingView init error")
        return false
    end

    self:setIsHDPanel(true)

    --读取ccbi
    local proxy = cc.CCBProxy:create()
    local ccbiUrl = "InnerSettingView_lua.ccbi"
    local tmpCCB = CCBReaderLoad(ccbiUrl, proxy, self)
    self:addChild(tmpCCB)
    self:setContentSize(tmpCCB:getContentSize())
    
    -- local extH = self:getExtendHeight()
    
    self.m_data = {}
    self.m_configData = {}      -- 用于存储其余表格数据
    gd = GlobalData:call("shared")
    ccud = cc.UserDefault:getInstance()

    -- self:changeBGHeight(self.m_popupBG)
    -- self:changeBGHeight(self.m_bg)

    -- local oldWidth = self.m_listContainer:getContentSize().width
    -- local oldHeight = self.m_listContainer:getContentSize().height
    -- self.m_listContainer:setContentSize(cc.size(oldWidth, oldHeight+extH))

    self.m_tabView = cc.TableView:create(self.m_listContainer:getContentSize())
    self.m_tabView:setDirection(cc.SCROLLVIEW_DIRECTION_VERTICAL)
    self.m_tabView:setVerticalFillOrder(cc.TABLEVIEW_FILL_TOPDOWN)
    self.m_tabView:setDelegate()
    self.m_tabView:setBounceable(false)
    self.m_tabView:registerScriptHandler(function(tab, idx) return self:cellSizeForTable(tab, idx) end, cc.TABLECELL_SIZE_FOR_INDEX)
    self.m_tabView:registerScriptHandler(function(tab, idx) return self:tableCellAtIndex(tab, idx) end, cc.TABLECELL_SIZE_AT_INDEX)
    self.m_tabView:registerScriptHandler(function(tab) return self:numberOfCellsInTableView(tab) end, cc.NUMBER_OF_CELLS_IN_TABLEVIEW)
    -- self.m_tabView:setTouchPriority(TouchPriority.Touch_Default)
    self.m_listContainer:addChild(self.m_tabView)

    self:setDataList()

    if self.showSettingType then
        local pos = 0
        for index, settingType in ipairs(self.m_data) do
            if settingType == self.showSettingType then
                pos = index - 1
            end
        end

        local cellHeight = CCCommonUtilsForLua:isIosAndroidPad() and 470 or 220
        local min = self.m_tabView:minContainerOffset()
        min.y = min.y + pos * cellHeight
        self.m_tabView:setContentOffset(min)
    end

    registerNodeEventHandler(self)
    -- registerTableViewHandler(self, self.m_tabView)

    self:setTitleName(getLang("101343"))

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

    return true
end

function InnerSettingView:onTouchBegan(x, y)
    return true
end

function InnerSettingView:onTouchEnded(x, y)
    
end

function InnerSettingView:onEnter()
end

function InnerSettingView:onExit()
end

function InnerSettingView:setDataList()
    self.m_data = nil
    self.m_data = {}
    self.m_configData = {}
    
    self.m_data[#self.m_data+1] = InnerSettingType.ISetting_Sound
    self.m_data[#self.m_data+1] = InnerSettingType.ISetting_TaskTips
    self.m_data[#self.m_data+1] = InnerSettingType.ISetting_Equip
    self.m_data[#self.m_data+1] = InnerSettingType.ISetting_DaltonStyle
    -- self.m_data[#self.m_data+1] = InnerSettingType.ISetting_HideMedal
    -- self.m_data[#self.m_data+1] = InnerSettingType.ISetting_ScrollEquip
    self.m_data[#self.m_data+1] = InnerSettingType.ISetting_CastleSkin
    self.m_data[#self.m_data+1] = InnerSettingType.ISetting_CastleClickPriority
    if gd:getProperty("analyticID") == "cn3" or gd:getProperty("analyticID") == "cn1" then
        self.m_data[#self.m_data+1] = InnerSettingType.ISetting_Download
    end
    self.m_data[#self.m_data+1] = InnerSettingType.ISetting_DBFileClean

    local isChatShareOpen = AllianceDailyController:call("isChatShareOpen")
    if isChatShareOpen==true then
        self.m_data[#self.m_data+1] = InnerSettingType.ISetting_AllianceDaily
    end
    -- [据点消息开关] 后期迁移至 PushSettingView，暂时屏蔽
    -- local neuralActivityCtrl = Drequire("game.NewWorldNeural.NeuralActivityController"):getInstance()
    -- if neuralActivityCtrl:isActFunOpen() then
    --     self.m_data[#self.m_data+1] = InnerSettingType.ISetting_StrongholdMsg
    -- end
    if CCCommonUtilsForLua:call("isTestPlatformAndServer", "Npc_princess")  then
        self.m_data[#self.m_data+1] = InnerSettingType.ISetting_PrincessTalk
    end
    if CCCommonUtilsForLua:call("isTestPlatformAndServer", "DailyBoxTip")  then
        self.m_data[#self.m_data+1] = InnerSettingType.ISetting_DailyActiveBoxTip
    end

    local playerInfo = gd:getProperty("playerInfo")
    local svipId = playerInfo:getProperty("SVIPLevel")+7009
    local v1 = CCCommonUtilsForLua:getPropById(tostring(svipId), "automatic")
    if v1=="1" then
        self.m_data[#self.m_data+1] = InnerSettingType.ISetting_SVIP_RECEIVE
    end

    self.m_data[#self.m_data+1] = InnerSettingType.ISetting_MarchPos
    self.m_data[#self.m_data+1] = InnerSettingType.ISetting_3GDown

    if CCCommonUtilsForLua:isFunOpenByKey("setting_3d")  then
        self.m_data[#self.m_data+1] = InnerSettingType.ISetting_AdvancedDisplay
    end

    local officer = 0
    if playerInfo and playerInfo:getProperty("officer")~="" then
        officer = tonumber(playerInfo:getProperty("officer"))
    end
    if officer>=216000 and officer<=216008 then
        self.m_data[#self.m_data+1] = InnerSettingType.ISetting_OfficerPicSmall
    end
    self.m_data[#self.m_data+1] = InnerSettingType.ISetting_ChatCountryBanner
    self.m_data[#self.m_data+1] = InnerSettingType.ISetting_CityName    

    if CCCommonUtilsForLua:isFunOpenByKey("share_image") then 
        self.m_data[#self.m_data+1] = InnerSettingType.ISetting_Share
    end
    if CCCommonUtilsForLua:isFunOpenByKey("use_multy_speed") then 
        self.m_data[#self.m_data+1] = InnerSettingType.ISetting_MultySpeed
    end
    if CCCommonUtilsForLua:isFunOpenByKey("chat_white") then
        self.m_data[#self.m_data+1] = InnerSettingType.Isetting_WhiteList
    end
    if GlobalData:call("getPlayerInfo"):getProperty("officer") == "216000" and CCCommonUtilsForLua:isFunOpenByKey("king_online") then 
        self.m_data[#self.m_data+1] = InnerSettingType.Isetting_KingNotification 
    end
    if CCCommonUtilsForLua:isFunOpenByKey("snk_ui") or CCCommonUtilsForLua:isFunOpenByKey("2018_christmas_transition") or CCCommonUtilsForLua:isFunOpenByKey("transition_movie") then 
        self.m_data[#self.m_data+1] = InnerSettingType.Isetting_Transition
    end
    if CCCommonUtilsForLua:isFunOpenByKey("alliance_mark_new_setting") and CCCommonUtilsForLua:isFunOpenByKey("alliance_mark_new") then 
        self.m_data[#self.m_data+1] = InnerSettingType.Isetting_AllianceMark
    end
   
    --怀旧服下这些关了
    if not GlobalDataCtr.checkIsGreenServer() then
        -- 红包发放设置
        self.m_data[#self.m_data+1] = InnerSettingType.ISetting_RedPacket
        -- 星盘陀螺仪
        self.m_data[#self.m_data+1] = InnerSettingType.ISetting_Gyroscope
        -- 轰炸按钮
        self.m_data[#self.m_data+1] = InnerSettingType.ISetting_Artillery
    end

  -- <Group id="setting_config">
  -- <ItemSpec id="192100" setting_key="setkey_alliance_chat_push" name="176599" des="176600" notify_native="1" defult_value="0"/>
  -- 
  -- setting_key是存储关键字, name为名字，des是描述， notify_native是否通知原生, defult_value 默认开关, function_on 是否判断开关 order 排序逻辑
    local settingConifg = CCCommonUtilsForLua:getGroupByKey("setting_config")
    local regCountry = PlayerInfoController:getRegCountry()
    local list = {}
    for id, data in pairs(settingConifg) do
        if UserSettingController.checkByOpen(data.setting_key) 
        and not UserSettingController.checkHideInCrossServer(data) then
            if string.isNilOrEmpty(data.reg) or string.isNilOrEmpty(regCountry) or string.find(data.reg, regCountry) then
                list[#list + 1] = data
            end
        end
    end
    table.sort(list, function(a, b)
        local orderA = atoi(a.order)
        local orderB = atoi(b.order)
        if orderA == orderB then
            return atoi(a.id) < atoi(b.id)
        else
            return orderA > orderB
        end
    end)

    for _, data  in ipairs(list) do
        local index = #self.m_data + 1
        self.m_data[index] = InnerSettingType.ISetting_ByConfigData
        -- 为兼容旧有数据，新建一个同index的表存储数据
        self.m_configData[index] = data
    end
    self.m_data[#self.m_data+1] = InnerSettingType.ISetting_Particle
    -- 省电模式
    self.m_data[#self.m_data + 1] = InnerSettingType.ISetting_LowFPS;
    self.m_tabView:reloadData()
end

function InnerSettingView:cellSizeForTable(table)
    if CCCommonUtilsForLua:isIosAndroidPad() then
        return 640, 470
    else
        return 640, 220
    end
end

function InnerSettingView:tableCellAtIndex(table, idx)
    dump("InnerSettingView::createcell   "..tostring(idx))
    if (idx >= #self.m_data) then
        return nil
    end
    
    local cell = table:dequeueCell()
    local infoType = self.m_data[idx + 1]
    dump("InnerSettingView::m_data   "..tostring(infoType))
    if cell then
        cell:setData(self.m_data[idx + 1], self.m_configData[idx+1])
    else
        cell = InnerCell:create(self.m_data[idx + 1], self.m_configData[idx+1], self)
    end
    return cell
end

function InnerSettingView:numberOfCellsInTableView(table)
    return math.ceil(#self.m_data / 1)
end

function InnerSettingView:onTipBtnClick(pSender, pCCControlEvent)
    local view = TipsView:call("create", getLang("108106"), 0)
    PopupViewController:addPopupView(view)
end


----------------------------------InnerCell---------------------------------

--functions
function InnerCell:create(index, infoData, parent_view) -- AllianceRankInfo | PlayerRankInfo*,int,int,Node*
    local view = InnerCell.new()
    if view:initView(index, infoData, parent_view) == false then
        return nil
    end
    return view
end


function InnerCell:initView(index, infoData, parent_view)
    self.m_parent_view = parent_view
    self.touchIndex="0"
    self.m_displayOpenCounter = 0
    self.m_openLog = 0
    self.m_index = index
    local proxy = cc.CCBProxy:create()
    local ccbiURL = "InnerSettingCell_lua.ccbi"
    local nodeccb = CCBReaderLoad(ccbiURL, proxy, self)
    if not nodeccb then
        dump("ccb is nil")
    end
    self:addChild(nodeccb)
    self:setContentSize(nodeccb:getContentSize())
    
    self:setData(index, infoData)

    registerNodeEventHandler(self)
    registerTouchHandler(self)

    return true
end

function InnerCell:setData(index, infoData)
    self.m_index = tonumber(index)
    self.m_infoData = infoData

    self.status1 = 0
    self.status2 = 0
    self.type = 0
    self.sound = 0
    if self.m_index == InnerSettingType.ISetting_Sound then
        self.status1 = ccud:getBoolForKey("isEffectOn", true)
        if self.status1==true then self.status1=1 else self.status1=0 end
        self.status2 = ccud:getBoolForKey("isBGMusicOn", true)
        if self.status2==true then self.status2=1 else self.status2=0 end

    elseif self.m_index == InnerSettingType.ISetting_TaskTips then
        self.status1 = ccud:getBoolForKey("TASK_TIPS_ON", true)

    elseif self.m_index == InnerSettingType.ISetting_Equip then
        local playerInfo = GlobalData:call("shared"):getProperty("playerInfo")
        self.status1 = playerInfo:getProperty("showEquip")
    elseif self.m_index == InnerSettingType.ISetting_RedPacket then
        self.status1 = PlayerInfoController:getRedPackState()
    elseif self.m_index == InnerSettingType.ISetting_Download then
        local _download = ccud:getStringForKey("isAutoDownloadOn", "1")
        if _download == "1" then
            self.status1 = 1
        end

    elseif self.m_index == InnerSettingType.ISetting_DaltonStyle then
        local playerInfo = GlobalData:call("shared"):getProperty("playerInfo")
        self.status1 = playerInfo:getProperty("isDaltonOn")

    elseif self.m_index == InnerSettingType.ISetting_HideMedal then
        local playerInfo = GlobalData:call("shared"):getProperty("playerInfo")
        self.status1 = playerInfo:getProperty("shouldShowMedal")

    elseif self.m_index == InnerSettingType.ISetting_ScrollEquip then
        local playerInfo = GlobalData:call("shared"):getProperty("playerInfo")
        self.status1 = playerInfo:getProperty("scrollEquip")

    elseif self.m_index == InnerSettingType.ISetting_CastleSkin then
        self.status1 = WorldController:call("getCastleSkinSwitch")

    elseif self.m_index == InnerSettingType.ISetting_DBFileClean then

    elseif self.m_index == InnerSettingType.ISetting_AllianceDaily then
        self.status1 = ccud:getBoolForKey("ALLIANCE_DAILY_CHAT_ON", true)

    elseif self.m_index == InnerSettingType.ISetting_CastleClickPriority then
        self.status1 = ccud:getBoolForKey("ISetting_CastleClickPriority", true)

    elseif self.m_index == InnerSettingType.ISetting_DailyActiveBoxTip then
        self.status1 = ccud:getBoolForKey("ISetting_DailyActiveBoxTip", true)

    elseif self.m_index == InnerSettingType.ISetting_PrincessTalk then
        self.status1 = ccud:getBoolForKey("ISetting_PrincessTalk", true)

    elseif self.m_index == InnerSettingType.ISetting_SVIP_RECEIVE then
        local playerInfo = gd:getProperty("playerInfo")
        local dtime = playerInfo:getProperty("vipEndTime") - GlobalData:call("shared"):call("getWorldTime")
        if dtime>0 and playerInfo:getProperty("SVIPLevel")>0 then
            self.status1 = ToolController:call("getInstance"):getProperty("svipReceiveRes")
        else
            self.status1 = 0
        end

    elseif self.m_index == InnerSettingType.ISetting_MarchPos then
        local playerInfo = GlobalData:call("shared"):getProperty("playerInfo")
        self.status1 = playerInfo:getProperty("shouldChangePos")

    elseif self.m_index == InnerSettingType.ISetting_3GDown then
        self.status1 = ccud:getBoolForKey("DATA_DOWNLOAD_SWITCH", true)

    elseif self.m_index == InnerSettingType.ISetting_OfficerPicSmall then
        local playerInfo = GlobalData:call("shared"):getProperty("playerInfo")
        self.status1 = CCCommonUtilsForLua:call("isOfficerPicSmall", playerInfo:getProperty("uid"))

    elseif self.m_index == InnerSettingType.ISetting_AdvancedDisplay then
        self.status1 = ccud:getBoolForKey("ISetting_AdvancedDisplay", true)

    elseif self.m_index == InnerSettingType.ISetting_ChatCountryBanner then
        local playerInfo = GlobalData:call("shared"):getProperty("playerInfo")
        self.status1 = playerInfo:getProperty("shouldShowBanner")
    elseif self.m_index == InnerSettingType.ISetting_CityName then
        self.status1 = ccud:getBoolForKey("ISetting_CityName", true)
    elseif self.m_index == InnerSettingType.ISetting_Artillery then
        self.status1 = ccud:getBoolForKey("ISetting_Artillery", true)
    elseif self.m_index == InnerSettingType.ISetting_Share then
        self.status1 = ccud:getBoolForKey("ISetting_Share", true)
    elseif self.m_index == InnerSettingType.ISetting_MultySpeed then
        self.status1 = ccud:getBoolForKey("ISetting_MultySpeed", true)
    elseif self.m_index == InnerSettingType.Isetting_WhiteList then
        self.status1 = ccud:getBoolForKey("Isetting_WhiteList",false)
    elseif self.m_index == InnerSettingType.ISetting_Gyroscope then
        self.status1 = ccud:getBoolForKey("ISetting_Gyroscope", false)
    elseif self.m_index == InnerSettingType.Isetting_KingNotification then
        self.status1 = ccud:getBoolForKey("Isetting_KingNotification", true)
    elseif self.m_index == InnerSettingType.Isetting_Transition then
        self.status1 = ccud:getBoolForKey("Isetting_Transition", true)
    elseif self.m_index == InnerSettingType.ISetting_Particle then
        self.status1 = ccud:getBoolForKey("ISetting_Particle", false)
        WorldController:call("getInstance"):setProperty("gHideParticle", false)
    elseif self.m_index == InnerSettingType.ISetting_ByConfigData then
        -- 通用配置模式
        -- local key = GlobalDataCtr.getUuid()..self.m_infoData.setting_key
        if UserSettingController.getUserSettingByKey(self.m_infoData.setting_key) then
            self.status1 = 1
        else
            self.status1 = 0
        end    
        -- self.status1 = ccud:getIntegerForKey(key, tonumber(key.defult_value) or 0)
    elseif self.m_index == InnerSettingType.Isetting_AllianceMark then
        self.status1 = ccud:getBoolForKey("Isetting_AllianceMark",true)
    elseif self.m_index == InnerSettingType.ISetting_LowFPS then
        self.status1 = ccud:getBoolForKey("ISetting_LowFPS", false);
    elseif self.m_index == InnerSettingType.ISetting_StrongholdMsg then
        self.status1 = ccud:getBoolForKey("ISetting_StrongholdMsg", true)
    end    

    if self.status1==true or self.status1==1 then 
        self.status1=1
    else
        self.status1=0
    end
    self:refreshView()
end

function InnerCell:onEnter()
    -- CCNode:onEnter()
    self:setTouchEnabled(true)
end

function InnerCell:onExit()
    self:setTouchEnabled(false)
    -- CCNode:onExit()
end

function InnerCell:onTouchBegan(x, y)
    if self.m_index == InnerSettingType.ISetting_Sound then
        if isTouchInside(self.m_11touchBtnBg, x, y) then
            self.touchIndex = "11"
            return true
        end

        if isTouchInside(self.m_12touchBtnBg, x, y) then
            self.touchIndex = "12"
            return true
        end
    elseif self.m_index ~= InnerSettingType.ISetting_DBFileClean then
        if isTouchInside(self.m_2touchBtnBg, x, y) then
            dump("touch began  onTouchBegan  InnerSettingType.ISetting_DBFileClean")
            self.touchIndex = "2"
            return true
        end
    end

    if self.m_index == InnerSettingType.ISetting_DBFileClean then
        if isTouchInside(self.m_dbCleanBtn, x, y) then --
            dump("touch began  onTouchBegan  InnerSettingType.ISetting_DBFileClean")
            self.m_dbCleanBtn:setHighlighted(true)
            self.touchIndex = "13"
            return true
        end
    end

    return false
end

function InnerCell:logBtnClick(btnIndex, btnStatus)
    -- dump(btnIndex, "InnerCell:logBtnClick+++")
end

function InnerCell:onTouchEnded(x, y)
    dump("InnerCell:onTouchEnded   "..tostring(self.touchIndex).."   "..tostring(self.status1).."   "..tostring(self.status2))
    if self.m_index == InnerSettingType.ISetting_ByConfigData then
        if self.m_infoData ==nil then
            return
        end

        if UserSettingController.canSetUserSettingByKey(self.m_infoData.setting_key) then
            if self.m_infoData.setting_key == "Privacy_Policy_2021" then
                self.m_dbCleanBtn:setHighlighted(false)
                InformationClearCommand:req()
                return
            end
            if CCCommonUtilsForLua:isFunOpenByKey("inner_setting_new") then
                -- 571530=启用旧版一键换装将无法使用主页面快捷切换功能，是否确定？
                local confirmFunc = function()
                    self.status1 = self.status1 == 1 and 0 or 1
                    UserSettingController.setUserSettingByKey(self.m_infoData.setting_key, self.status1)
                    -- 设置关联项的开关
                    if self.m_infoData.next_setting_key and self.m_infoData.next_setting_key ~= "" then
                        UserSettingController.setUserSettingByKey(self.m_infoData.next_setting_key, self.status1)
                    end
                    if self.m_parent_view then
                        local offset = self.m_parent_view.m_tabView:getContentOffset()
                        self.m_parent_view:setDataList()
                        self.m_parent_view.m_tabView:setContentOffset(offset)
                    end

                    if self.status1 == 1 then
                        cc.UserDefault:getInstance():setIntegerForKey("QuickSwitchEquipmentDialog_v2020", 0)
                        CCUserDefault:sharedUserDefault():flush()
                    end
                end

                local now_status = UserSettingController.getUserSettingByKey(self.m_infoData.setting_key)
                if now_status and self.m_infoData.close_warning and self.m_infoData.close_warning ~= "" then
                    YesNoDialog:call("showYesNoFun", getLang(self.m_infoData.close_warning), cc.CallFunc:create(confirmFunc), getLang("confirm"), nil, getLang("cancel_btn_label"))
                else
                    confirmFunc()
                end
            else
                self.status1 = self.status1 == 1 and 0 or 1
                UserSettingController.setUserSettingByKey(self.m_infoData.setting_key, self.status1)
                if self.status1 == 1 then
                    cc.UserDefault:getInstance():setIntegerForKey("QuickSwitchEquipmentDialog_v2020", 0)
                    CCUserDefault:sharedUserDefault():flush()
                end    
            end
        end

    elseif (self.touchIndex=="11" or self.touchIndex=="2") and self.status1==0 then
        self.status1 = 1
        if self.m_index == InnerSettingType.ISetting_Sound then
            ccud:setBoolForKey("isEffectOn", true)
            LuaController:flyHint("", "", getLang("101349"))

        elseif self.m_index == InnerSettingType.ISetting_TaskTips then
            ccud:setBoolForKey("TASK_TIPS_ON", true)
            LuaController:flyHint("", "", getLang("101399"))

        elseif self.m_index == InnerSettingType.ISetting_Equip then
            utils.requestServer("equip.show", 
                {{"show", CCInteger:create(1)}}, nil, 
                function(tbl)
                    local playerInfo = GlobalData:call("shared"):getProperty("playerInfo")
                    playerInfo:setProperty("showEquip", true)
                end
            )

        elseif self.m_index == InnerSettingType.ISetting_RedPacket then
            local cmd = innerSettingCmd.SetRedPackageStatusCommand:create(1)
            cmd:send()

        elseif self.m_index == InnerSettingType.ISetting_DaltonStyle then
            local cmd = innerSettingCmd.daltoncmd:create(1)
            cmd:send()
            LuaController:flyHint("", "", getLang("113854"))

        elseif self.m_index == InnerSettingType.ISetting_HideMedal then
            local cmd = innerSettingCmd.medelshowcmd:create(1)
            cmd:send()

        elseif self.m_index == InnerSettingType.ISetting_Download then
            ccud:setStringForKey("isAutoDownloadOn", "1")
            LuaController:flyHint("", "", "您已经成功开启了自动下载")

        elseif self.m_index == InnerSettingType.ISetting_ScrollEquip then
            EquipmentController:call("setScrollEquipSwitch", 1)
            self.m_displayOpenCounter = self.m_displayOpenCounter+1
            if self.m_displayOpenCounter==10 then
                self.m_displayOpenCounter = 0
                local dict = CCDictionary:create() 
                dict:setObject(CCString:create("setLogLevel2"), "name")
                LuaController:call("getNotifyInLua", dict)
                LUA_DEBUG = 1
                LuaController:flyHint("", "", "debug mode start")
            end


        elseif self.m_index == InnerSettingType.ISetting_CastleSkin then
            WorldController:call("setCastleSkinSwitch", true)
            self.m_displayOpenCounter = self.m_displayOpenCounter+1
            if self.m_displayOpenCounter==10 then
                local bDisplayStats = cc.Director:getInstance():isDisplayStats()
                bDisplayStats = not bDisplayStats
                cc.Director:getInstance():setDisplayStats(bDisplayStats)
                ccud:setBoolForKey("DISPLAYSTATS", bDisplayStats)
                self.m_displayOpenCounter = 0
            end

        elseif self.m_index == InnerSettingType.ISetting_AllianceDaily then
            ccud:setBoolForKey("ALLIANCE_DAILY_CHAT_ON", true)

        elseif self.m_index == InnerSettingType.ISetting_CastleClickPriority then
            ccud:setBoolForKey("ISetting_CastleClickPriority", true)
            LuaController:flyHint("", "", getLang("113873"))

        elseif self.m_index == InnerSettingType.ISetting_DailyActiveBoxTip then
            ccud:setBoolForKey("ISetting_DailyActiveBoxTip", true)

        elseif self.m_index == InnerSettingType.ISetting_PrincessTalk then
            ccud:setBoolForKey("ISetting_PrincessTalk", true)
            self.m_displayOpenCounter = self.m_displayOpenCounter+1
            if self.m_displayOpenCounter==10 then
                PopupViewController:call("removeAllPopupView")
                UIComponent:call("UIHide")
            end

        elseif self.m_index == InnerSettingType.ISetting_SVIP_RECEIVE then
            local playerInfo = gd:getProperty("playerInfo")
            local dtime = playerInfo:getProperty("vipEndTime") - GlobalData:call("shared"):call("getWorldTime")
            if dtime>0 and playerInfo:getProperty("SVIPLevel")>0 then
                ToolController:call("startSetSvipReceiveRes", 1)
            else
                self.status1 = 0
            end

        elseif self.m_index == InnerSettingType.ISetting_MarchPos then
            local cmd = innerSettingCmd.marchPosShowcmd:create(1)
            cmd:send()

        elseif self.m_index == InnerSettingType.ISetting_3GDown then
            ccud:setBoolForKey("DATA_DOWNLOAD_SWITCH", true)
            DynamicResourceController2:call("set3GDownRes", true)

        elseif self.m_index == InnerSettingType.ISetting_OfficerPicSmall then
            local cmd = innerSettingCmd.OfficerPicSmallCommand:create(1)
            cmd:send()
            local playerInfo = gd:getProperty("playerInfo")
            local uid = playerInfo:getProperty("uid")
            CCCommonUtilsForLua:call("setOfficerPicSmall", uid, true)

        elseif self.m_index == InnerSettingType.ISetting_AdvancedDisplay then
            CCCommonUtilsForLua:call("setGis3dWorld", true)
            ccud:setBoolForKey("ISetting_AdvancedDisplay", true)

            self.m_displayOpenCounter = self.m_displayOpenCounter+1
            if self.m_displayOpenCounter==10 then
                local playerInfo = gd:call("getPlayerInfo")
                playerInfo:setProperty("gmFlag", 1)
                PlayerInfoController:setGmFlag(1)

                LuaController:call("flyHint", "", "", "IAMHEREASALWAYS")
            end
        
        elseif self.m_index == InnerSettingType.ISetting_Artillery then
            ccud:setBoolForKey("ISetting_Artillery", true)

        elseif self.m_index == InnerSettingType.ISetting_Share then
            ccud:setBoolForKey("ISetting_Share", true)

        elseif self.m_index == InnerSettingType.ISetting_MultySpeed then
            ccud:setBoolForKey("ISetting_MultySpeed", true)
        
        elseif self.m_index == InnerSettingType.Isetting_WhiteList then
            ccud:setBoolForKey("Isetting_WhiteList",true)
        elseif self.m_index == InnerSettingType.Isetting_KingNotification then
            local cmd = innerSettingCmd.KingNotificationShowCommand:create(1)
            cmd:send()
            ccud:setBoolForKey("Isetting_KingNotification", true)
        elseif self.m_index == InnerSettingType.Isetting_Transition then
            ccud:setBoolForKey("Isetting_Transition", true)
        elseif self.m_index == InnerSettingType.ISetting_Gyroscope then
            ccud:setBoolForKey("ISetting_Gyroscope", true)
        elseif self.m_index == InnerSettingType.Isetting_AllianceMark then
            ccud:setBoolForKey("Isetting_AllianceMark",true)
        elseif self.m_index == InnerSettingType.ISetting_Particle then
            MyPrint("ISetting_Particle set true")
            ccud:setBoolForKey("ISetting_Particle", true)
            WorldController:call("getInstance"):setProperty("gHideParticle", true)
        elseif self.m_index == InnerSettingType.ISetting_ChatCountryBanner then
            local cmd = innerSettingCmd.bannercmd:create(1)
            cmd:send()
            -- LuaController:flyHint("", "", getLang("200002"))
        elseif self.m_index == InnerSettingType.ISetting_LowFPS then
            ccud:setBoolForKey("ISetting_LowFPS", true);
            cc.Director:getInstance():enableUseSlowFPS(true);
        elseif self.m_index == InnerSettingType.ISetting_StrongholdMsg then
            local cmd = innerSettingCmd.NeutralOpMsgShowCommand:create(1)
            cmd:send()
            ccud:setBoolForKey("ISetting_StrongholdMsg", true)
        elseif self.m_index == InnerSettingType.ISetting_CityName then
            ccud:setBoolForKey("ISetting_CityName", true)
            self.m_displayOpenCounter = self.m_displayOpenCounter+1
            if self.m_displayOpenCounter==10 then
                self.m_displayOpenCounter = 0
                local playerInfo = gd:getProperty("playerInfo")
                local wuniPayFlag = playerInfo:getProperty("wuniPayFlag")
                dump(wuniPayFlag, "wuniPayFlag is: ")
                if wuniPayFlag == 1 then
                    if self.m_showWuniPayFlag then
                        self.m_showWuniPayFlag = false
                    else
                        local curCount = playerInfo:getProperty("wuniPayCurCount")
                        dump(curCount, "curCount is: ")
                        self.m_2desText:setString(_lang("5200135")..tostring(curCount));
                        self.m_showWuniPayFlag = true
                    end
                end
            end

        end
    elseif self.touchIndex=="12" and self.status2==0 then
        self.status2 = 1
        ccud:setBoolForKey("isBGMusicOn",true)

        local bgMusicName = SoundController:call("sharedSound"):call("getBG_NAME")
        bgMusicName = tostring(bgMusicName)
        local pf = cc.Application:getInstance():getTargetPlatform()
        if (pf ~= cc.PLATFORM_OS_IPHONE and pf ~= cc.PLATFORM_OS_IPAD) then
            SoundController:call("sharedSound"):call("loadMusicByName", bgMusicName)
        end
        SoundController:call("sharedSound"):call("playBGMusic", bgMusicName)
        postNotification("skySoundUpdate")

        LuaController:flyHint("", "", getLang("101348"))
 
    elseif (self.touchIndex=="11" or self.touchIndex=="2") and self.status1==1 then
        dump("ISetting_MarchPos fubinadsfasdf  。。。"..tostring(self.m_index))
        self.status1 = 0
        if self.m_index == InnerSettingType.ISetting_Sound then
            ccud:setBoolForKey("isEffectOn", false)
            LuaController:flyHint("", "", getLang("101346"))

        elseif self.m_index == InnerSettingType.ISetting_TaskTips then
            ccud:setBoolForKey("TASK_TIPS_ON", false)
            LuaController:flyHint("", "", getLang("101347"))

        elseif self.m_index == InnerSettingType.ISetting_Equip then
            utils.requestServer("equip.show", 
                {{"show", CCInteger:create(0)}}, nil, function(tbl)
                    local playerInfo = GlobalData:call("shared"):getProperty("playerInfo")
                    playerInfo:setProperty("showEquip", false)
                end
            )
        elseif self.m_index == InnerSettingType.ISetting_RedPacket then
            local cmd = innerSettingCmd.SetRedPackageStatusCommand:create(0)
            cmd:send()

        elseif self.m_index == InnerSettingType.ISetting_DaltonStyle then
            local cmd = innerSettingCmd.daltoncmd:create(0)
            cmd:send()
            LuaController:flyHint("", "", getLang("113855"))

        elseif self.m_index == InnerSettingType.ISetting_HideMedal then
            local cmd = innerSettingCmd.medelshowcmd:create(0)
            cmd:send()

        elseif self.m_index == InnerSettingType.ISetting_Download then
            ccud:setStringForKey("isAutoDownloadOn", "0")
            LuaController:flyHint("", "", "您已经成功关闭了自动下载")

        elseif self.m_index == InnerSettingType.ISetting_ScrollEquip then
            EquipmentController:call("setScrollEquipSwitch", 0)

        elseif self.m_index == InnerSettingType.ISetting_CastleSkin then
            WorldController:call("setCastleSkinSwitch", false)

        elseif self.m_index == InnerSettingType.ISetting_AllianceDaily then
            ccud:setBoolForKey("ALLIANCE_DAILY_CHAT_ON", false)

        elseif self.m_index == InnerSettingType.ISetting_CastleClickPriority then
            ccud:setBoolForKey("ISetting_CastleClickPriority", false)
            LuaController:flyHint("", "", getLang("113872"))

        elseif self.m_index == InnerSettingType.ISetting_DailyActiveBoxTip then
            ccud:setBoolForKey("ISetting_DailyActiveBoxTip", false)

        elseif self.m_index == InnerSettingType.ISetting_Particle then
            ccud:setBoolForKey("ISetting_Particle", false)
            WorldController:call("getInstance"):setProperty("gHideParticle", false)
        elseif self.m_index == InnerSettingType.ISetting_PrincessTalk then
            ccud:setBoolForKey("ISetting_PrincessTalk", false)

        elseif self.m_index == InnerSettingType.ISetting_SVIP_RECEIVE then
            local playerInfo = gd:getProperty("playerInfo")
            local dtime = playerInfo:getProperty("vipEndTime") - GlobalData:call("shared"):call("getWorldTime")
            if dtime>0 and playerInfo:getProperty("SVIPLevel")>0 then
                ToolController:call("startSetSvipReceiveRes", 0)
            else
                self.status1 = 1
            end

        elseif self.m_index == InnerSettingType.ISetting_MarchPos then
            local cmd = innerSettingCmd.marchPosShowcmd:create(0)
            cmd:send()

        elseif self.m_index == InnerSettingType.ISetting_3GDown then
            ccud:setBoolForKey("DATA_DOWNLOAD_SWITCH", false)
            DynamicResourceController2:call("set3GDownRes", false)

        elseif self.m_index == InnerSettingType.ISetting_OfficerPicSmall then
            local cmd = innerSettingCmd.OfficerPicSmallCommand:create(0)
            cmd:send()
            local playerInfo = gd:getProperty("playerInfo")
            local uid = playerInfo:getProperty("uid")
            CCCommonUtilsForLua:call("setOfficerPicSmall", uid, false)

        elseif self.m_index == InnerSettingType.ISetting_AdvancedDisplay then
            CCCommonUtilsForLua:call("setGis3dWorld", false)
            ccud:setBoolForKey("ISetting_AdvancedDisplay", false)

        elseif self.m_index == InnerSettingType.ISetting_Artillery then
            ccud:setBoolForKey("ISetting_Artillery", false)

        elseif self.m_index == InnerSettingType.ISetting_Share then
            ccud:setBoolForKey("ISetting_Share", false)
            self:logBtnClick(tostring(InnerSettingType.ISetting_Share), "0")

        elseif self.m_index == InnerSettingType.ISetting_MultySpeed then
            ccud:setBoolForKey("ISetting_MultySpeed", false)

        elseif self.m_index == InnerSettingType.Isetting_WhiteList then
            ccud:setBoolForKey("Isetting_WhiteList", false)
        elseif self.m_index == InnerSettingType.Isetting_KingNotification then
            local cmd = innerSettingCmd.KingNotificationShowCommand:create(0)
            cmd:send()
            ccud:setBoolForKey("Isetting_KingNotification", false)
        elseif self.m_index == InnerSettingType.Isetting_Transition then
            ccud:setBoolForKey("Isetting_Transition", false)
        elseif self.m_index == InnerSettingType.ISetting_Gyroscope then
            ccud:setBoolForKey("ISetting_Gyroscope", false)
        elseif self.m_index == InnerSettingType.Isetting_AllianceMark then
            ccud:setBoolForKey("Isetting_AllianceMark",false)
        elseif self.m_index == InnerSettingType.ISetting_ChatCountryBanner then
            local cmd = innerSettingCmd.bannercmd:create(0)
            cmd:send()
            -- LuaController:flyHint("", "", getLang("200003"))
        elseif self.m_index == InnerSettingType.ISetting_LowFPS then
            ccud:setBoolForKey("ISetting_LowFPS", false);
            cc.Director:getInstance():enableUseSlowFPS(false);
        elseif self.m_index == InnerSettingType.ISetting_StrongholdMsg then
            local cmd = innerSettingCmd.NeutralOpMsgShowCommand:create(0)
            cmd:send()
            ccud:setBoolForKey("ISetting_StrongholdMsg", false)
        elseif self.m_index == InnerSettingType.ISetting_CityName then
            ccud:setBoolForKey("ISetting_CityName", false)
        end
    elseif self.touchIndex=="12" and self.status2==1 then
        self.status2 = 0
        ccud:setBoolForKey("isBGMusicOn",false)
        SoundController:call("sharedSound"):call("stopAllMusic")
        LuaController:flyHint("", "", getLang("101345"))
        local pf = cc.Application:getInstance():getTargetPlatform()
        if (pf ~= cc.PLATFORM_OS_IPHONE and pf ~= cc.PLATFORM_OS_IPAD) then
            CCCommonUtilsForLua:call("callChatServericeFunByID", 1)
        end
        postNotification("skySoundUpdate")
    elseif self.touchIndex=="13" then
        self.m_dbCleanBtn:setHighlighted(false)
        local function confirmFunc()
            self:onOKCleanDBFile()
        end
        YesNoDialog:show(getLang("132129"), confirmFunc)
    end

    ccud:flush()
    self:refreshView()
end

function InnerCell:refreshView()
    dump("InnerCell:refreshView m_index is: "..tostring(self.m_index))
    if self.m_index == InnerSettingType.ISetting_ByConfigData then
        self.m_TitleText:setString(_lang(self.m_infoData.name))
        if self.m_infoData.setting_key == "Privacy_Policy_2021" then
            self.m_2desText:setString("")
            self.m_3desText:setString(_lang(self.m_infoData.des));
            self.m_dbCleanBtn:setTouchPriority(TouchPriority.Touch_Popup_Item);
            self.m_dbCleanBtn:setSwallowsTouches(false);
            self.m_dbCleanBtn:setTouchEnabled(false)
            self.m_dbCleanBtn:setEnabled(false)
            CCCommonUtilsForLua:setButtonTitle(self.m_dbCleanBtn, getLang("132127")) --132127=清除
            self.m_nodeType1:setVisible(false)
            self.m_nodeType2:setVisible(false)
            self.m_nodeType3:setVisible(true)
        else
            self.m_2desText:setString(_lang(self.m_infoData.des))
        end

    elseif self.m_index == InnerSettingType.ISetting_Sound then
        self.m_TitleText:setString(_lang("101341"))
        self.m_nodeType1:setVisible(true)
        self.m_nodeType2:setVisible(false)
        self.m_nodeType3:setVisible(false)

        if self.status1==0 then
            CCCommonUtilsForLua:setSpriteGray(self.m_11touchBtnBg, true)
            CCCommonUtilsForLua:setSpriteGray(self.m_11touchBtn1, true)
            self.m_11touchBtn:setPositionX(-29)
            self.m_11touchBtn1:setPositionX(-29)
        else
            CCCommonUtilsForLua:setSpriteGray(self.m_11touchBtnBg, false)
            CCCommonUtilsForLua:setSpriteGray(self.m_11touchBtn1, false)
            self.m_11touchBtn:setPositionX(29)
            self.m_11touchBtn1:setPositionX(29)
        end
        if self.status1==0 then --音效开关
            self.m_soundOnSpr:setVisible(false)
            self.m_soundOffSpr:setVisible(true)
        else
            self.m_soundOnSpr:setVisible(true)
            self.m_soundOffSpr:setVisible(false)
        end

        if self.status2==0 then
            CCCommonUtilsForLua:setSpriteGray(self.m_12touchBtnBg, true)
            CCCommonUtilsForLua:setSpriteGray(self.m_12touchBtn1, true)
            self.m_12touchBtn:setPositionX(-29)
            self.m_12touchBtn1:setPositionX(-29)
        else
            CCCommonUtilsForLua:setSpriteGray(self.m_12touchBtnBg, false)
            CCCommonUtilsForLua:setSpriteGray(self.m_12touchBtn1, false)
            self.m_12touchBtn:setPositionX(29)
            self.m_12touchBtn1:setPositionX(29)
        end
        if self.status2==0 then --音乐开关
            self.m_musicOnSpr:setVisible(false)
            self.m_musicOffSpr:setVisible(true)
        else
            self.m_musicOnSpr:setVisible(true)
            self.m_musicOffSpr:setVisible(false)
        end

    elseif self.m_index == InnerSettingType.ISetting_TaskTips then
        self.m_TitleText:setString(_lang("101344"));
        self.m_2desText:setString(_lang("101342"));

    elseif self.m_index == InnerSettingType.ISetting_Equip then
        self.m_TitleText:setString(_lang("113800"));
        self.m_2desText:setString(_lang("113801"));

    elseif self.m_index == InnerSettingType.ISetting_RedPacket then
        self.m_TitleText:setString(_lang("301106"));
        self.m_2desText:setString(_lang("301107"));

    elseif self.m_index == InnerSettingType.ISetting_Download then
        self.m_TitleText:setString("自动下载设置");
        self.m_2desText:setString("是否关闭游戏安装包自动下载");

    elseif self.m_index == InnerSettingType.ISetting_DaltonStyle then
        self.m_TitleText:setString(_lang("113852"));
        self.m_2desText:setString(_lang("113853"));

    elseif self.m_index == InnerSettingType.ISetting_ChatCountryBanner then
        self.m_TitleText:setString(_lang("200000"));
        self.m_2desText:setString(_lang("200001"));

    elseif self.m_index == InnerSettingType.ISetting_HideMedal then
        self.m_TitleText:setString(_lang("150339"));
        self.m_2desText:setString(_lang("150340"));

    elseif self.m_index == InnerSettingType.ISetting_ScrollEquip then
        self.m_TitleText:setString(_lang("111669"));
        self.m_2desText:setString(_lang("111670"));

    elseif self.m_index == InnerSettingType.ISetting_CastleSkin then
        self.m_TitleText:setString(_lang("101461"));
        self.m_2desText:setString(_lang("101462"));

    elseif self.m_index == InnerSettingType.ISetting_DBFileClean then
        self.m_TitleText:setString(_lang("132126"));
        self.m_3desText:setString(_lang("132128"));
        self.m_dbCleanBtn:setTouchPriority(TouchPriority.Touch_Popup_Item);
        self.m_dbCleanBtn:setSwallowsTouches(false);
        self.m_dbCleanBtn:setTouchEnabled(false)
        self.m_dbCleanBtn:setEnabled(false)
        CCCommonUtilsForLua:setButtonTitle(self.m_dbCleanBtn, getLang("132127")) --132127=清除
        self.m_nodeType1:setVisible(false)
        self.m_nodeType2:setVisible(false)
        self.m_nodeType3:setVisible(true)

    elseif self.m_index == InnerSettingType.ISetting_AllianceDaily then
        self.m_TitleText:setString(_lang("134056"));
        self.m_2desText:setString(_lang("134057"));

    elseif self.m_index == InnerSettingType.ISetting_CastleClickPriority then
        self.m_TitleText:setString(_lang("113870"));
        self.m_2desText:setString(_lang("113871"));

    elseif self.m_index == InnerSettingType.ISetting_DailyActiveBoxTip then
        self.m_TitleText:setString(_lang("106211"));
        self.m_2desText:setString(_lang("106212"));

    elseif self.m_index == InnerSettingType.ISetting_PrincessTalk then
        self.m_TitleText:setString(_lang("106214"));
        self.m_2desText:setString(_lang("106215"));

    elseif self.m_index == InnerSettingType.ISetting_SVIP_RECEIVE then
        self.m_TitleText:setString(_lang("137617"));
        self.m_2desText:setString(_lang("137618"));

    elseif self.m_index == InnerSettingType.ISetting_MarchPos then
        self.m_TitleText:setString(_lang("113875"));
        self.m_2desText:setString(_lang("113876"));

    elseif self.m_index == InnerSettingType.ISetting_3GDown then
        self.m_TitleText:setString(_lang("113877"));
        self.m_2desText:setString(_lang("113878"));

    elseif self.m_index == InnerSettingType.ISetting_OfficerPicSmall then
        self.m_TitleText:setString(_lang("113883"));
        self.m_2desText:setString(_lang("113885"));

    elseif self.m_index == InnerSettingType.ISetting_AdvancedDisplay then
        self.m_TitleText:setString(_lang("113881"));
        self.m_2desText:setString(_lang("113882"));
    elseif self.m_index == InnerSettingType.ISetting_Particle then
        self.m_TitleText:setString(_lang("113886"))
        self.m_2desText:setString(_lang("113887"))
    elseif self.m_index == InnerSettingType.ISetting_CityName then
        self.m_TitleText:setString(_lang("5200134"));
        self.m_2desText:setString(_lang("5200135"));
        if self.m_showWuniPayFlag then
            local playerInfo = gd:getProperty("playerInfo")
            local curCount = playerInfo:getProperty("wuniPayCurCount")
            self.m_2desText:setString(_lang("5200135")..tostring(curCount));
        end

    elseif self.m_index == InnerSettingType.ISetting_Share then
        -- 4100031=截图分享功能
        -- 4100032=是否开启截图分享功能
        self.m_TitleText:setString(_lang("4100031"));
        self.m_2desText:setString(_lang("4100032"));
    elseif self.m_index == InnerSettingType.ISetting_Artillery then
        self.m_TitleText:setString(_lang("9490075"));
        self.m_2desText:setString(_lang("9490076"));
    elseif self.m_index == InnerSettingType.ISetting_MultySpeed then
        self.m_TitleText:setString(_lang("4249150"));
        self.m_2desText:setString(_lang("4249151"));
    elseif self.m_index == InnerSettingType.Isetting_WhiteList then
        self.m_TitleText:setString(_lang("115846"))
        self.m_2desText:setString(_lang("101743"))
    elseif self.m_index == InnerSettingType.ISetting_Gyroscope then
        self.m_TitleText:setString(_lang("221095"))
        self.m_2desText:setString(_lang("221096"))
    elseif self.m_index == InnerSettingType.Isetting_KingNotification then
        self.m_TitleText:setString(_lang("112181"))
        self.m_2desText:setString(_lang("112182"))
    elseif self.m_index == InnerSettingType.Isetting_Transition then
        self.m_TitleText:setString(_lang("112198"))
        self.m_2desText:setString(_lang("112199"))
    elseif self.m_index == InnerSettingType.Isetting_AllianceMark then
        self.m_TitleText:setString(_lang("134101")) --联盟标记
        self.m_2desText:setString(_lang("134111"))
    elseif self.m_index == InnerSettingType.ISetting_LowFPS then
        self.m_TitleText:setString(_lang("9712450")); --省电模式
        self.m_2desText:setString(_lang("9712451"));
    elseif self.m_index == InnerSettingType.ISetting_StrongholdMsg then
        self.m_TitleText:setString(_lang("53169858"))
        self.m_2desText:setString(_lang("53169859"))
    end

    if self.m_index == InnerSettingType.ISetting_Sound or 
        self.m_index == InnerSettingType.ISetting_DBFileClean or 
        (self.m_infoData and self.m_infoData.setting_key == "Privacy_Policy_2021") 
    then
    else
        self.m_nodeType1:setVisible(false)
        self.m_nodeType2:setVisible(true)
        self.m_nodeType3:setVisible(false)
        self:resetSwitch()
    end
end

function InnerCell:resetSwitch()
    if self.status1==0 then
        CCCommonUtilsForLua:setSpriteGray(self.m_2touchBtnBg, true)
        CCCommonUtilsForLua:setSpriteGray(self.m_2touchBtn1, true)
        self.m_2touchBtn:setPositionX(-29)
        self.m_2touchBtn1:setPositionX(-29)
    else
        CCCommonUtilsForLua:setSpriteGray(self.m_2touchBtnBg, false)
        CCCommonUtilsForLua:setSpriteGray(self.m_2touchBtn1, false)
        self.m_2touchBtn:setPositionX(29)
        self.m_2touchBtn1:setPositionX(29)
    end
end

function InnerCell:onOKCleanDBFile()
    CCCommonUtilsForLua:call("callChatServericeFunByID", 2)
end

return InnerSettingView
