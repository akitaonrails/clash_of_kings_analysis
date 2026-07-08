-- @Author: tangwen
-- @Desc:   钻石拼多多 管理类
-- @Note:   None

local superClass = require("game.controller.KpiActMgr")
local LibaoGroupBuyMgr = class("LibaoGroupBuyMgr",superClass)


local _instance = nil
function LibaoGroupBuyMgr.getInstance()
    if _instance == nil then
        _instance = LibaoGroupBuyMgr.new()
        guiCommonGlobal.controllerAutoPurge(_instance)
    end
    return _instance
end

function LibaoGroupBuyMgr.Drequire(  )
    _instance:purge()
    _instance = nil
    Drequire("game.LiBao.GroupBuy.LibaoGroupBuyMgr").getInstance()
end

function LibaoGroupBuyMgr:ctor()
    superClass.ctor(self,"57520","LibaoGroupBuy_face","lot_buy")
end

function LibaoGroupBuyMgr:reset(  )
    superClass.reset(self)
    self.m_curData = nil
end

function LibaoGroupBuyMgr:_getEvent( eventKey )
    local infoEvent = self[eventKey]
    if not infoEvent then
        infoEvent = utils.getEventClass(  ):create()
        self[eventKey] = infoEvent
    end
    return infoEvent
end

function LibaoGroupBuyMgr:getInfoEvent(  )
    return self:_getEvent("m_infoEvent")
end

function LibaoGroupBuyMgr:getGroupEvent(  )
    return self:_getEvent("m_groupEvent")
end

function LibaoGroupBuyMgr:getDiamondChangeEvent(  )
    return self:_getEvent("m_diamondChangeEvent")
end

function LibaoGroupBuyMgr:showMainView(  )
	if not isCrossServerNow() then
        if CCLoadSprite:call("loadDynamicResourceByName", self.m_dynRes) then
            utils.requestServer( 'lotbuy.data', nil, nil, function ( tbl )
                self.m_curData = tbl
                local view = Drequire("game.LiBao.GroupBuy.LibaoGroupBuyLibaoView"):create(tbl)
                PopupViewController:addPopupInView(view)
            end , true)
        else
            self:getResNoticer():showNotice()
        end
    end
end

function LibaoGroupBuyMgr:showPddView( itemId,purpose )
	if not isCrossServerNow() then
        if CCLoadSprite:call("loadDynamicResourceByName", self.m_dynRes) then
            local view = Drequire("game.LiBao.GroupBuy.LibaoGroupBuyView"):create()
            PopupViewController:addPopupInView(view)

            if not string.isNilOrEmpty(itemId) then
                view:toggleToItemId(itemId)
                if purpose == "create" then
                    self:requestCreateGroup(itemId)
                end
            end

            if not purpose or  purpose == "join" then
                self:requestGroup()
            end
            return view
        else
            self:getResNoticer():showNotice()
        end
    end
end

function LibaoGroupBuyMgr:getCurData(  )
    return self.m_curData
end

function LibaoGroupBuyMgr:requestInfo(  )
	utils.requestServer( 'lotbuy.data', nil, nil, function ( tbl )
        self.m_curData = tbl
        self:getInfoEvent():emit(tbl)
	end , true)
end

function LibaoGroupBuyMgr:requestGroup(  )  
    utils.requestServer( 'lotbuy.groupdata', nil, nil, function ( tbl )
        self.m_groupData = tbl
        self:getGroupEvent():emit(tbl)
    end , true)
end

function LibaoGroupBuyMgr:requestCreateGroup( itemId )
    utils.requestServer( 'lotbuy.creatgroup', {{"itemId",CCString:create(itemId)}}, nil, function ( tbl )
        self:getDiamondChangeEvent():emit()
        if self.m_curData then
            table.insertUnique(self.m_curData.memberArray,
            {uid=utils.getSelfUid(),groupCreateTime=tbl.createTime,groupItemId=itemId,rewardTime='0'},function ( cur )
                return cur.groupCreateTime == tbl.createTime
            end)
            self:getInfoEvent():emit()
        end
        if self.m_groupData then
            table.insert(self.m_groupData.groupArray,tbl)
            self:getGroupEvent():emit(self.m_groupData)
        else
            utils.requestServer( 'lotbuy.groupdata', nil, nil, function ( tbl2 )
                self.m_groupData = tbl2
                self:getGroupEvent():emit(tbl2)
            end )
        end
    end , true)
end

function LibaoGroupBuyMgr:requestJoinGroup( groupId )
    utils.requestServer( 'lotbuy.joingroup', {{"groupCreateTime",CCString:create(tostring(groupId) )}}, nil, function ( tbl )
        self:getDiamondChangeEvent():emit()
        if self.m_curData then
            table.insertUnique(self.m_curData.memberArray,
            {uid=utils.getSelfUid(),groupCreateTime=tbl.createTime,groupItemId=tbl.itemId,rewardTime='0'},function ( cur )
                return cur.groupCreateTime == tbl.createTime
            end)
            self:getInfoEvent():emit()
        end
        
        if self:updateGroupData(tbl,groupId) then
            self:getGroupEvent():emit(self.m_groupData)
        end
    end , true)
end

function LibaoGroupBuyMgr:requestQuitGroup( groupId )
    utils.requestServer( 'lotbuy.outgroup', {{"groupCreateTime",CCString:create(tostring(groupId))}}, nil, function ( tbl )
        self:getDiamondChangeEvent():emit()
        if self.m_curData then
            local _,idx = table.find(self.m_curData.memberArray,function ( cur )
                return cur.groupCreateTime == groupId
            end)
            if idx then
                table.remove( self.m_curData.memberArray, idx )
            end
            self:getInfoEvent():emit()
        end
        if self:updateGroupData(tbl,groupId) then
            self:getGroupEvent():emit(self.m_groupData)
        end
    end , true)
end

function LibaoGroupBuyMgr:requestReward( groupId )
    utils.requestServer( 'lotbuy.rewardgroup', {{"groupCreateTime",CCString:create(tostring(groupId))}}, nil, function ( tbl )
        if self.m_curData then
            local find_info = table.find(self.m_curData.memberArray,function ( cur )
                return cur.groupCreateTime == groupId
            end)

            if find_info then
                find_info.rewardTime = tbl.rewardTime
            end
        end
        self:getGroupEvent():emit(self.m_groupData)
    end , true)
end

function LibaoGroupBuyMgr:updateGroupData( tbl,groupId )
    if self.m_groupData then
        local find_info,idx = table.find(self.m_groupData.groupArray,function ( cur )
            return tostring(cur.createTime) == tostring(groupId)
        end)
        if find_info then
            find_info.memberIds = tbl.memberIds
            find_info.status = tbl.status
            find_info.membersArray = tbl.membersArray
            if table.isNilOrEmpty(find_info.membersArray) then
                table.remove( self.m_groupData.groupArray, idx )
            end
            return true
        end
    end
end

function LibaoGroupBuyMgr:updateCurData( tbl,groupId )
    if self.m_curData then
        local find_info,idx = table.find(self.m_curData.memberArray,function ( cur )
            return tostring(cur.groupCreateTime) == tostring(groupId)
        end)

        if find_info then
            find_info.memberIds = tbl.memberIds
        end
    end
end

function LibaoGroupBuyMgr:getEndTime(  )
    return self.m_curData and tonumber(self.m_curData.endTime or 0) / 1000
end

function LibaoGroupBuyMgr:getItemData( itemId )
    return self.m_curData and self.m_curData.lotBuyArray and table.find(self.m_curData.lotBuyArray,function ( cur )
        return cur.itemId == itemId
    end)
end

function LibaoGroupBuyMgr:getLotBuyArray(  )
    return self.m_curData and self.m_curData.lotBuyArray
end

function LibaoGroupBuyMgr:getLibaoTemplate(  )
    local tempLibao = self.m_tempLibao
    if not tempLibao then
        tempLibao = utils.jsonDecode([[
            {"popup_image":"LiBao_zhaiyue_default","m_bestSeller":0,"price":"9999.99","bought":false,"m_speedGiftType":-1,"m_info":"","qq":"648","para5":"","oldprice":"9999.99","kg":"1000","show_type":"","buyMore":false,"para2":"","dollar":"99.99","group_type":"","m_sellCount":0,"para1":"","popup":"900","name":"600000","md5":"d9cd9e411e7b8ea55aaa11e038a23009","percent":"10000","refresh":"","rate":"","dmm":"11800","group_rate":0,"couponItem":"","count":0,"time":0,"gift_show":"","m_sortorder":0,"vk":"1040","item":"","end":1567123199,"buyLimit":"1","only_once":"1","subPop":"500","type":"3","para4":"1","id":"20190829","product_id":"gold_5","exDataMap":["900"],"para3":"6","equipment":"","group":0,"nowBuyTimes":"0","isPayCallBack":false,"start":"1567008000000","gold_doller":"0","m_slogan":"600000","m_stamp":"","m_freeFlag":true}
            ]])
        self.m_tempLibao = tempLibao
    end
    return tempLibao
end

function LibaoGroupBuyMgr:getSwitchNames(  )
    local lotBuyArray = self.m_curData and self.m_curData.lotBuyArray
    if lotBuyArray then
        local res = {}
        for _,v in ipairs(lotBuyArray) do
            local itemId = v.itemId
            local ld = self:getLotDataByItemId(itemId)
            if not string.isNilOrEmpty(ld.title) then
                table.insert(res,getLang(ld.title))
            else
                local tp = utils.getExtendClass( 'currencyComponent',true ):create(nil,v.currType,v.currId)
                table.insert(res,v.currNum .. tp:getName())
            end
        end
        return res
    end
end

function LibaoGroupBuyMgr:itemId2idx( itemId )
    local lotBuyArray = self.m_curData and self.m_curData.lotBuyArray
    if not table.isNilOrEmpty(lotBuyArray) then
        local _,idx = table.find(lotBuyArray,function ( cur )
            return cur.itemId == itemId
        end)
        return idx
    end
end

function LibaoGroupBuyMgr:getLocalData(  )
    local lot_data = self.m_lot_data
    if not lot_data then
        lot_data = CCCommonUtilsForLua:getGroupByKey("lot_buy")
        self.m_lot_data = lot_data
    end
    return lot_data
end

function LibaoGroupBuyMgr:getLotDataByItemId( itemId )
    local lot_data = self:getLocalData()
    return lot_data and lot_data[itemId] or {
        itemId = itemId,
        addPic = '',
        title = '',
        chatinfo= ''
    }
end

function LibaoGroupBuyMgr:isSelfJoinThisGroup( itemId )
    return self.m_curData and self.m_curData.memberArray and (not not table.find(self.m_curData.memberArray,function ( cur )
        return cur.groupItemId == itemId
    end))
end

function LibaoGroupBuyMgr:getSelfUid(  )
    local self_uuid = self.m_self_uuid
    if not self_uuid then
        self_uuid = utils.getSelfUid()
        self.m_self_uuid = self_uuid
    end
    return self_uuid
end

--2019新版聊天消息回调
function LibaoGroupBuyMgr:handleClickMessage( pData )
    local shareKey = pData.key
    local itemId = pData.itemId
    if shareKey and itemId then
        if isCrossServerNow() then
            CCCommonUtilsForLua:call("flyHint", "", "", getLang("610002"))
        else
            if shareKey == self:getChatShareKey() then
                if self.m_curData then
                    self:showPddView(itemId)
                else
                    utils.requestServer( 'lotbuy.data', nil, nil, function ( tbl )
                        self.m_curData = tbl
                        self:showPddView(itemId)
                    end , true)
                end
            end
        end
    end
end

--老版聊天消息回调
function LibaoGroupBuyMgr:touchShareMsg(shareKey, param)

end

function LibaoGroupBuyMgr:getChatShareKey(  )
    return "LibaoGroupBuyAlli"
end

function LibaoGroupBuyMgr:sendToChat( itemId, where )
    self.m_chat_sdr_map = self.m_chat_sdr_map or {}
    local chat_sdr = self.m_chat_sdr_map[where]
    if not chat_sdr then
        local libao_ld = self:getLotDataByItemId(itemId)
        chat_sdr = utils.getExtendClass('chatPusher',true):create(
            self:getChatShareKey(),
            libao_ld.chatinfo or '',
            '0',
            {tonumber(libao_ld.chatcd or '30'),where == "alliance" and "9900343" or "9900344","ecgnc_background_chat_bubble_business_travel_blessing","9900327"}
        )
        self.m_chat_sdr_map[where] = chat_sdr
    end
	chat_sdr:send({itemId=itemId},where)
end

return LibaoGroupBuyMgr