--盲盒活动
-- 服务器 返回数据格式,
--1奖池是多个rewardId,
--2抽奖结果单开全开是rewardId中的内容数组
--3开结果推送给其他人的是rewardId
local BlindBoxCtl = class("BlindBoxCtl")
local _BlindBoxInstance = nil
BOX_OPEN_TYPE={
    ALL = 1,--全开
    ONE = 2,--单开
    ONE_GUESS = 3,--单开竞猜
}

function BlindBoxCtl.getInstance()
    if not _BlindBoxInstance then
        _BlindBoxInstance = BlindBoxCtl.new()
    end

    return _BlindBoxInstance
end

function BlindBoxCtl:ctor()
    self.actId = "57648"
   
    self.boxData= {} --盒子数据
   
    self.specialItemIds = {} --隐藏款
    self.costItemId = ""
    self.costNum = 0
    self.costAll = 0
    
    self.rankData = {} --排行榜
    self:initConfig()
    self:initEvent()
end
function BlindBoxCtl:initEvent()
    local str = CCUserDefault:sharedUserDefault():getStringForKey("BlindBox_list_log_data","")
    if str ~= "" then
        local json = require("CommonLib.dkjson")
        local str = json.decode(str)
        self.m_eventData = str
    else
        self.m_eventData = {}
    end
end
function BlindBoxCtl:onEvent(name)
    if not self.m_eventData[name] then
        self.m_eventData[name] = {
            count = 0
        }
    end
    self.m_eventData[name].count = self.m_eventData[name].count + 1
    LogController:postEventLog("BLIND_BOX_TYPY_IN", {uid=PlayerInfoController:getUid(), name=name, count=self.m_eventData[name].count})
    local json = require("CommonLib.dkjson")
    local str = json.encode(self.m_eventData)
    CCUserDefault:sharedUserDefault():setStringForKey("BlindBox_list_log_data", str)
	cc.UserDefault:getInstance():flush()
end
function BlindBoxCtl:initConfig()
    local specialItemIds = CCCommonUtilsForLua:call("getPropByIdGroup","activity_panel",  self.actId, "para1")
    self.m_theme = CCCommonUtilsForLua:call("getPropByIdGroup","activity_panel",  self.actId, "key")
    for i,v in ipairs(string.split(specialItemIds,";")) do
        self.specialItemIds[v] = 1
    end
end
function BlindBoxCtl:setCellUI(uiParam,itemId)
    if uiParam.uiName then
        local toolName = getLang(CCCommonUtilsForLua:getPropById(tostring(itemId), "name"))
        local skin = CCCommonUtilsForLua:call("getPropById", tostring(itemId), "skin")
        if skin and skin ~= "" then
            toolName = getLang(skin)
        end
        uiParam.uiName:setString(toolName)
    end
    if uiParam.uiPic then
        local iconStr = CCCommonUtilsForLua:getPropByIdGroup("goods", tostring(itemId), "icon")..".png"
        local sf = CCLoadSprite:call("getSF", iconStr) 
        uiParam.uiPic:setSpriteFrame(sf)
    end
    if uiParam.uiSpine then
        local statusId = luaXmlController:getPropByIdGroup("goods", itemId, "para1")
        local ainfo = AvatarController:getInstance():call("getAvatarInfoByStatusId", atoi(statusId))
        if ainfo then 
            uiParam.uiSpine:removeAllChildren()
            local avatarType = ainfo:call("getAvatarType")
            local skinName = (avatarType == AvatarType_Castle or avatarType == AvatarType_Aura) 
            and ainfo:call("getOutCastleConfigName") or ainfo:call("getName")
            local avatarShow = Drequire("game.avatar.AvatarFaceShowView").new(skinName)
            uiParam.uiSpine:addChild(avatarShow)
            avatarShow:setScale(0.4)
        end
    end
end

--主界面信息
function BlindBoxCtl:reqData()
    utils.requestServer( 'mystery_boxes.ui', 
            {}, nil, function ( tbl )
              
               self:parseData(tbl)
               
            end ,nil)

end
function BlindBoxCtl:parseData(tbl)
    --dump(tbl,"BlindBoxCtl:parseData------",10)
    --抽奖消耗的道具ID
    if tbl.costItem then
        self.costItemId = tbl.costItem
    end
    --单抽消耗道具数量
    if tbl.rewardCost then
        self.costNum = tonumber(tbl.rewardCost)
    end
    --一键端盒消耗道具数量
    if tbl.rewardAllCost then
        self.costAll = tonumber(tbl.rewardAllCost)
    end
    --盒子的数据
    if tbl.boxArray then
        self.boxData = {}
        for i,v in ipairs(tbl.boxArray) do
            -- isOpen：是否开启 ，boxId：服务器用的rewardID，leftShareNum：剩余分享次数,quizEndTIme竞猜结束时间
            local index = tonumber(v.index)
            self.boxData[index] = {isOpen = v.isOpen == "1",boxId = v.rewardId ,leftShareNum = tonumber(v.hasShareNum),quizEndTIme = tonumber(v.quizEndTIme or 0)/1000}
        end
    end
    --奖池数据 ,服务器给传的是rewardId,一个rewardId里边只有一个道具,rewardID是服务器使用，客户端使用reward中道具ID
    if tbl.rewardPool then
        local list = {}
        self.commonPool = {}
        self.specialPool = {}
        for i,v in ipairs(tbl.rewardPool) do
            if v.special == "1" then
                table.insert( self.specialPool,{rewardId = v.rewardId,power = tonumber(v.specialPower or 0)})
            else
                table.insert( self.commonPool,{rewardId = v.rewardId,power = tonumber(v.power or 0)})
            end
            local rewards = GlobalData:call("getCachedRewardData",  v.rewardId)
            if not rewards then
               table.insert(list,v.rewardId)
            end
        end
        if #list > 0 then
            GlobalData:call("shared"):call("requestMultiRewardData", list)
         end
    end
  
    
    CCSafeNotificationCenter:postNotification("BlindBox_refresh")
   
end

--服务器返回的抽奖结果{type,value={itemID...}} 格式,
function BlindBoxCtl:getResultCommonSpecial(rewardArr)
     local special = {}
     local common = {}
     if not table.isNilOrEmpty(rewardArr) then
        for i,v in ipairs(rewardArr) do
         if self:isSpecial(v.value.itemId) then
            table.insert(special,v.value.itemId)
         else
            table.insert(common,v.value.itemId)
         end
       end
    end
     return common,special
end

--奖池配的rewardId中的数据 是否获得
function BlindBoxCtl:isGetRewardPoolItems(rewardPool)
    local list = {}
    for i,v in ipairs(rewardPool) do
        local reward = GlobalData:call("getCachedRewardData", v.rewardId)
        if reward == nil then
            table.insert(list,v.rewardId)
        end
    end
    if #list > 0 then
        GlobalData:call("shared"):call("requestMultiRewardData", list)
    end
    return #list== 0 
end
function BlindBoxCtl:isSpecial(itemId)
    return self.specialItemIds[itemId] ~= nil
end

--请求图鉴数据
function BlindBoxCtl:reqAtlas(uid,successCallback)
    utils.requestServer( 'mystery_boxes.handbook', 
    {{"boxUid",CCString:create(uid)}}, nil, function ( tbl ,params)
        CCSafeNotificationCenter:postNotification("BlindBoxAtlas_refresh",params)
    end ,nil)
end

--开盲盒 type 1 一键端盒 2 单开盲盒
function BlindBoxCtl:reqOpen(type,boxId,successCallback)
    utils.requestServer( 'mystery_boxes.open', 
            {{"type",CCInteger:create(type)},{"rewardId",CCString:create(boxId)}}, nil, function ( tbl )
                if successCallback then
                    successCallback(tbl)
                end
                --更新背包
                for k,v in pairs(tbl.rewardArr) do
                    local itemId = v.value.itemId
                    local count = v.value.count
                    local uuid = v.value.uuid
                    ToolController:call("addTool", tonumber(itemId), tonumber(count),uuid)                
                end   
                self:reqData()
               
             end ,nil)
end
--分享到联盟频道竞猜
function BlindBoxCtl:reqShare(boxId,successCallBack,boxIndex)
    utils.requestServer( 'mystery_boxes.share', 
    {{"rewardId",CCString:create(boxId)}}, nil, function ( tbl )
        if not table.isNilOrEmpty(tbl.rewardArr) then
            createTableFlyReward(tbl.rewardArr)
        end
       self:shareToChat("BLIND_BOX_SHARE",{dialog = "9461792",boxId = boxId})
       if self.boxData[boxIndex] then
          self.boxData[boxIndex].leftShareNum = self.boxData[boxIndex].leftShareNum - 1
          self.boxData[boxIndex].quizEndTIme = tonumber(tbl.quizEndTIme)/1000
       end
       if successCallBack then
          successCallBack()
       end
     end ,nil)
end
function BlindBoxCtl:shareToChat(key,param)
    local playerInfo = GlobalData:call("getPlayerInfo")
    if playerInfo:call("isInAlliance") == false then
        CCCommonUtilsForLua:call("flyHint", "", "", getLang("108105"))
        return
    end
   
    local mineUid = playerInfo:getProperty("uid")
    local myAllianceId = playerInfo:call("getAllianceId")
    local actid = self.actId 
    local dialog =  param.dialog 
    
    local param = 
    {
        key = key,
        uid = mineUid,
        actId = actid,
        boxId = param.boxId,
    }
    --回调参数
    local json = require("CommonLib.dkjson")
    local paramStr = json.encode(param)
    local tData = {
        channelType = 1,
        channelId = myAllianceId,
        content = dialog,
        post = 39,
        extra = 
        {     
            sourceType = 1,
            isShowHorn = 0,
            isSelfCanClick = 0,
            recordClickStatu = 0,
            contentInfo = 
            {
                contentType = 2,
                clickInfo =
                {
                    jumpType = 1,
                    param = paramStr,
                },
                replaceWords =
                {
                    {
                        content = "",
                        contentType = 2,
                        color =  "#0000ff"
                    },
                }
            }
        }
  }
   require("game.controller.ChatSharedController").onSharedChatDialogV2019(tData)
   CCCommonUtilsForLua:call("flyHint", "", "", getLang("111137"))
 end

--竞猜
function BlindBoxCtl:reqGuess(uid,boxId,itemId,successCallBack)
    utils.requestServer( 'mystery_boxes.quiz', 
    {{"boxUid",CCString:create(uid)},{"rewardId",CCString:create(boxId)},{"quizRewardId",CCString:create(itemId)}}, nil, function ( tbl )
       
        if successCallBack then
            successCallBack(tbl)
        end
       
     end ,nil,function ()
         --竞猜请求失败 弹出统一提示竞猜已结束 弹出主界面
         PopupViewController:call("removeAllPopupView")
        self:showPopView()
        LuaController:flyHint("", "", getLang("9461803")) 
     end)
end 

--点击聊天分享
function BlindBoxCtl:handlerMessageClick(data)
    if data.uid == PlayerInfoController:getUid() then
        return 
    end
    if self:isListMode() then
        if table.isNilOrEmpty(self.m_listData ) then
            self:reqDataNew()
        end
        self:reqGuessBoxByGroupId(data.name, data.groupId, data.uid, data.boxId)
    else
        if table.isNilOrEmpty(self.commonPool ) then
            self:reqData()
        end
        self:reqGuessBox(data.uid,data.boxId)
    end
end
-- 请求聊天对话分享的盲盒数据
function BlindBoxCtl:reqGuessBox(uid,boxId)
    utils.requestServer( 'mystery_boxes.click_share', 
    {{"boxUid",CCString:create(uid)},{"rewardId",CCString:create(boxId)}}, nil, function ( tbl )
       
        if tbl.isOpen == "1" then
            --提示盲盒已经被打开了
            self:showPopView()
            LuaController:flyHint("", "", getLang("9461794")) 
        elseif  tonumber(tbl.quizEndTIme or 0) /1000 <= getTimeStamp() then
            --提示本次竞猜已结束
            self:showPopView()
            LuaController:flyHint("", "", getLang("9461803")) 
        else
            local view = nil
            if self.m_theme then
                view = Drequire("game.activity.BlindBox.BlindBoxGuessView"):createWithTheme(self.m_theme, tbl)
            else
                view = Drequire("game.activity.BlindBox.BlindBoxGuessView"):create(tbl)
            end
            PopupViewController:addPopupInView(view)
        end
    end ,nil)
end


--排行榜数据-----------------------------------------
---请求排行榜信息
function BlindBoxCtl:requestRankInfo( rankKey,selfId,rankType)
	utils.requestServer( 'syncRank.info', { 
        {"rankKey",CCString:create(rankKey)},
        {"selfId",CCString:create(selfId)},
        {"rankType",CCString:create(rankType)},}, nil, function ( tbl )
        self.rankData[rankKey] = {rankList = {},curPage = 0,maxPage = 0,selfrank = 0}
        self:parseRankData(tbl, self.rankData[rankKey])
	end )
end
--请求分页信息
function BlindBoxCtl:requestRankPage( rankKey,selfId,rankType,page)
	utils.requestServer( 'syncRank.page', { 
        {"rankKey",CCString:create(rankKey)},
        {"selfId",CCString:create(selfId)},
        {"rankType",CCString:create(rankType)},
        {"page",CCInteger:create(page)}}, nil, function ( tbl )
        self:parseRankData(tbl, self.rankData[rankKey])
	end )
end
function BlindBoxCtl:parseRankData(tbl,rankData)
    --dump(tbl,"parseRankData-----",10)
    if tbl.pagenum then
        rankData.maxPage = tonumber(tbl.pagenum)
    end
    if tbl.infoDic.page then
        rankData.curPage = tonumber(tbl.infoDic.page or 0)
    end
    if tbl.pageSize then
        rankData.pageSize = atoi(tbl.pageSize)
    end
    if tbl.rank and #tbl.rank > 0 then
       for i, v in ipairs(tbl.rank) do
         
           table.insert(rankData.rankList,v)
           if i == rankData.pageSize then
              local rankType = tbl.infoDic.rankKey
              v.requestNextPage = function (index)
                   local nowData = self.rankData[rankType]
                   if index ==  #nowData.rankList  and (nowData.curPage + 1 )< nowData.maxPage then
                      self:requestRankPage(tbl.infoDic.rankKey,tbl.infoDic.selfId,tbl.infoDic.rankType,nowData.curPage + 1)
                   end
              end
           end
       end
    end
    if tbl.completedNum then
        rankData.num = tonumber(tbl.completedNum )
     end
     if tbl.specialNum then
        rankData.num = tonumber(tbl.specialNum )
     end
    CCSafeNotificationCenter:postNotification("BlindBox_rank")
end
-------------------------------------------------------------
--盲盒卷是否否用
function BlindBoxCtl:isItemEnough(need)
    local count = getToolCount(self.costItemId)
    local isEnough = count >= need
    if  isEnough then
        return isEnough
    end
    local view = Drequire("game.CommonPopup.ItemGetMethodView"):create(self.costItemId)
    if view then
        PopupViewController:addPopupView(view)
    else
        LuaController:flyHint("", "", getLang("102198"))--102198=道具不足
    end
    return isEnough
end
--获得外显buff内容
function BlindBoxCtl:getAvatarBuffContent(itemId)
    local baseBuff = AvatarBuffController:getBufListById(itemId)
	local content = ""
    for i,v in ipairs(baseBuff) do
        local format = i == #baseBuff and "" or "\n"
        content  = content..getLang(v.dialogId,tostring(v.effValue))..format
    end
    return content
end

--设置气泡
function BlindBoxCtl:setQipao(lb,spr9,desc)
    lb:setString(desc)
    local size = lb:getContentSize()
    local width = size.width
    if width > 100 then
        lb:setDimensions(100,0)
        width = 100
    end
    spr9:setPreferredSize(cc.size(width+80, size.height +50))
end

function BlindBoxCtl:isOpen( ... )
    if  not CCCommonUtilsForLua:isFunOpenByKey("mystery_boxes") then
        CCCommonUtilsForLua:call("flyHint", "", "", getLang("102192"))
        return false
    end
    local obj = ActivityController:call("getActObj", self.actId)
    if obj then
        local sT = tonumber(obj:getProperty("startTime"))
        local eT = tonumber(obj:getProperty("endTime"))
        self.startTime = sT
        self.endTime = eT
        local nowtime = getWorldTime()
        if nowtime >= sT  and nowtime < eT then
           return true
        end
    end
    return false
end

function BlindBoxCtl:showPopView()
    if self:isOpen() then
        local view = nil
        if self:isListMode() then
            view = Drequire("game.activity.BlindBox.BlindBoxListView"):create()
        else
            if self.m_theme and self.m_theme ~= "" then
                view = Drequire("game.activity.BlindBox.BlindBoxMainView"):createWithTheme(self.m_theme)
            else
                view = Drequire("game.activity.BlindBox.BlindBoxMainView"):create()
            end
        end
        PopupViewController:addPopupInView(view)
    end
end

function BlindBoxCtl:showAtlasView(uid,isDisplay)
    local view = Drequire("game.activity.BlindBox.BlindBoxAtlasView"):create(uid,isDisplay)
    PopupViewController:addPopupView(view)
    return view
end
function BlindBoxCtl:showAtlasViewTheme(theme)
    local view = Drequire("game.activity.BlindBox.BlindBoxAtlasView"):createWithTheme(theme)
    PopupViewController:addPopupView(view)
    return view
end
function BlindBoxCtl:purge()
    _BlindBoxInstance = nil
end


function BlindBoxCtl:showAtlasNewView(info, uid,isDisplay)
    local view = Drequire("game.activity.BlindBox.BlindBoxAtlasNewView"):create(info, uid,isDisplay)
    PopupViewController:addPopupView(view)
    return view
end

function BlindBoxCtl:parseListData(tbl)
    --dump(tbl,"BlindBoxCtl:parseData------",10)
    --抽奖消耗的道具ID
    if tbl.costItem then
        self.costItemId = tbl.costItem
    end
    --单抽消耗道具数量
    if tbl.rewardCost then
        self.costNum = tonumber(tbl.rewardCost)
    end
    --盒子的数据
    self.m_listData = {}
    if tbl.info then
        for i,v in ipairs(tbl.info) do
            local temp = {}
            for i2,v2 in ipairs(v.boxArray) do
                -- isOpen：是否开启 ，boxId：服务器用的rewardID，leftShareNum：剩余分享次数,quizEndTIme竞猜结束时间
                local index = tonumber(v2.index)
                temp[index] = {
                    isOpen = v2.isOpen == "1",
                    boxId = v2.rewardId ,
                    leftShareNum = tonumber(v2.hasShareNum),
                    quizEndTIme = tonumber(v2.quizEndTIme or 0)/1000}
            end
            self.m_listData[v.key] = {name=v.key, boxData=temp, costAll=tonumber(v.rewardAllCost), groupId=v.groupId, index=tonumber(v.index), isNew=v.isNew=="1"}
        end
    end
    --奖池数据 ,服务器给传的是rewardId,一个rewardId里边只有一个道具,rewardID是服务器使用，客户端使用reward中道具ID
    if tbl.info then
        local list = {}
        for i,v in ipairs(tbl.info) do
            local common = {}
            local special = {}
            for i2,v2 in ipairs(v.rewardPool) do
                if v2.special == "1" then
                    table.insert(special,{isOpen=v2.isOpen == "1", rewardId = v2.rewardId,power = tonumber(v2.specialPower or 0)})
                else
                    table.insert(common,{isOpen=v2.isOpen == "1", rewardId = v2.rewardId,power = tonumber(v2.power or 0)})
                end
                local rewards = GlobalData:call("getCachedRewardData",  v2.rewardId)
                if not rewards then
                   table.insert(list,v2.rewardId)
                end
            end
            self.m_listData[v.key].commonPool = common
            self.m_listData[v.key].specialPool = special
        end
        if #list > 0 then
            GlobalData:call("shared"):call("requestMultiRewardData", list)
            self.m_rewardList = list
        end
    end

    CCSafeNotificationCenter:postNotification("BlindBox_refresh_new")
end

function BlindBoxCtl:reqDataNew()
    utils.requestServer('mystery_boxes.ui_new', nil, nil, function ( tbl )
        self:parseListData(tbl)
    end ,nil)
end

--请求图鉴数据
function BlindBoxCtl:reqAtlasGroupId(groupId, uid,successCallback)
    utils.requestServer( 'mystery_boxes.handbook_new', 
    {{"groupId",CCInteger:create(groupId)}, {"boxUid",CCString:create(uid)}}, nil, function ( tbl ,params)
        CCSafeNotificationCenter:postNotification("BlindBoxAtlas_refresh_new",params)
    end ,nil)
end

function BlindBoxCtl:reqOpenByGroupId(groupId, type, boxId, successCallback)
    utils.requestServer( 'mystery_boxes.open_new', 
            {
                {"groupId",CCInteger:create(groupId)}, 
                {"type",CCInteger:create(type)},
                {"rewardId",CCString:create(boxId)}
            }, nil, function ( tbl )
                if successCallback then
                    successCallback(tbl)
                end
                --更新背包
                for k,v in pairs(tbl.rewardArr) do
                    local itemId = v.value.itemId
                    local count = v.value.count
                    local uuid = v.value.uuid
                    ToolController:call("addTool", tonumber(itemId), tonumber(count),uuid)                
                end   
                self:reqDataNew()
               
             end ,nil)
end

function BlindBoxCtl:getViewDataByName(name)
    return self.m_listData[name]
end

function BlindBoxCtl:isSpecialNew(itemId)
    return self.specialItemIds[itemId] ~= nil
end

function BlindBoxCtl:reqShareByGroupId(name, groupId, boxId,successCallBack,boxIndex)
    utils.requestServer( 'mystery_boxes.share_new', 
    {{"groupId",CCInteger:create(groupId)}, {"rewardId",CCString:create(boxId)}}, nil, function ( tbl )
        if not table.isNilOrEmpty(tbl.rewardArr) then
            createTableFlyReward(tbl.rewardArr)
        end
       self:shareToChatNew("BLIND_BOX_SHARE",{dialog = "9461792",boxId = boxId, name = name, groupId = groupId})
       if self.m_listData[name].boxData[boxIndex] then
            self.m_listData[name].boxData[boxIndex].leftShareNum = self.m_listData[name].boxData[boxIndex].leftShareNum - 1
            self.m_listData[name].boxData[boxIndex].quizEndTIme = tonumber(tbl.quizEndTIme)/1000
       end
       if successCallBack then
          successCallBack()
       end
     end ,nil)
end

function BlindBoxCtl:reqGuessBoxByGroupId(name, groupId, uid,boxId)
    utils.requestServer( 'mystery_boxes.click_share_new', 
    {{"groupId",CCInteger:create(groupId)},{"boxUid",CCString:create(uid)},{"rewardId",CCString:create(boxId)}}, nil, function ( tbl )
       
        if tbl.isOpen == "1" then
            --提示盲盒已经被打开了
            self:showPopView()
            LuaController:flyHint("", "", getLang("9461794")) 
        elseif  tonumber(tbl.quizEndTIme or 0) /1000 <= getTimeStamp() then
            --提示本次竞猜已结束
            self:showPopView()
            LuaController:flyHint("", "", getLang("9461803")) 
        else
            local info = self:getViewDataByName(name)
            if info then
                local view = Drequire("game.activity.BlindBox.BlindBoxGuessNewView"):create(info, tbl)
                PopupViewController:addPopupInView(view)
            end
        end
    end ,nil)
end

function BlindBoxCtl:isListMode()
    return CCCommonUtilsForLua:isFunOpenByKey("mystery_boxes_new")
end

function BlindBoxCtl:reqGuessByGroupId(groupId, uid,boxId,itemId,successCallBack)
    utils.requestServer( 'mystery_boxes.quiz_new', 
    {{"groupId",CCInteger:create(groupId)},{"boxUid",CCString:create(uid)},{"rewardId",CCString:create(boxId)},{"quizRewardId",CCString:create(itemId)}}, nil, function ( tbl )
       
        if successCallBack then
            successCallBack(tbl)
        end
       
     end ,nil,function ()
         --竞猜请求失败 弹出统一提示竞猜已结束 弹出主界面
        PopupViewController:call("removeAllPopupView")
        self:showPopView()
        -- LuaController:flyHint("", "", getLang("9461803")) 
     end)
end 

function BlindBoxCtl:shareToChatNew(key,param)
    local playerInfo = GlobalData:call("getPlayerInfo")
    if playerInfo:call("isInAlliance") == false then
        CCCommonUtilsForLua:call("flyHint", "", "", getLang("108105"))
        return
    end
   
    local mineUid = playerInfo:getProperty("uid")
    local myAllianceId = playerInfo:call("getAllianceId")
    local actid = self.actId 
    local dialog =  param.dialog 
    
    local param = 
    {
        key = key,
        uid = mineUid,
        actId = actid,
        boxId = param.boxId,
        name = param.name,
        groupId = param.groupId
    }
    --回调参数
    local json = require("CommonLib.dkjson")
    local paramStr = json.encode(param)
    local tData = {
        channelType = 1,
        channelId = myAllianceId,
        content = dialog,
        post = 39,
        extra = 
        {     
            sourceType = 1,
            isShowHorn = 0,
            isSelfCanClick = 0,
            recordClickStatu = 0,
            contentInfo = 
            {
                contentType = 2,
                clickInfo =
                {
                    jumpType = 1,
                    param = paramStr,
                },
                replaceWords =
                {
                    {
                        content = "",
                        contentType = 2,
                        color =  "#0000ff"
                    },
                }
            }
        }
  }
   require("game.controller.ChatSharedController").onSharedChatDialogV2019(tData)
   CCCommonUtilsForLua:call("flyHint", "", "", getLang("111137"))
 end

function BlindBoxCtl:setCellAvatar(itemId)
    local iconStr = "BlindBox_"..CCCommonUtilsForLua:getPropByIdGroup("goods", tostring(itemId), "icon")..".png"
    return CCLoadSprite:call("getSF", iconStr) 
end

function BlindBoxCtl:getCellName(name)
    if not self.m_cellNames then
        self.m_cellNames = {
            DunHuang = "52691503",
            Water = "52691502",
            Soldier = "52691501",
            Sports = "52691504",
            Dragon = "52691506",
        }
    end
    return getLang(self.m_cellNames[name])
end

 return BlindBoxCtl
