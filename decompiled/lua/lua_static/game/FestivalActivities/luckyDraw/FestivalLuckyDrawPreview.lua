--@Description: 节日宝箱抽奖奖池预览界面
--@Author: HanXiaoQiang
--@Date: 2019-12-10 14:01:19
--@LastEditTime: 2019-12-10 17:58:04
--@LastEditors: HanXiaoQiang

local FestivalLuckyDrawPreview = class("FestivalLuckyDrawPreview",function() return PopupBaseView:create() end)

function FestivalLuckyDrawPreview.create(activityId)
    local view = FestivalLuckyDrawPreview.new()
    Drequire("game.FestivalActivities.luckyDraw.FestivalLuckyDrawPreview_ui"):create(view, 0)
    registerTouchHandler(view)
    view:setTouchEnabled(true)
    if view:initView(activityId) then return view end
end
 
function FestivalLuckyDrawPreview:initView(activityId)
    self.actId = activityId
    self.luckDrawCtl = require("game.FestivalActivities.luckyDraw.FestivalLuckyDrawController").getInstance()
    self.rewardIds = self.luckDrawCtl:getPreviewRewardIds(activityId)  
    self.v_xmlData = {}
    local key
    for k,v in pairs(CCCommonUtilsForLua:getGroupByKey("festival_box_rate") or {}) do
        key = v.item.."_"..v.group_index
        self.v_xmlData[key] = {rate = v.rate, effect = v.effect}
        self.v_xmlData[v.group_index] = {title=v.name}
    end
    self:setData()
    return true
end

--@description:刷新列表 
--@param : nil
--@return: nil
function FestivalLuckyDrawPreview:setData()    
    self.reqRewardCount = 0 --记这个值主要是为了避免没有加载到rewardId内容，而进行的数次刷新，等到用到的rewardId数据都获取到了只刷新一次就够了
    self.v_data = {}
    local rewardIdList = {} 
    for _,rewardId in ipairs(self.rewardIds) do
        table.insert( self.v_data, {title = self.v_xmlData[rewardId] and self.v_xmlData[rewardId].title or ""})
        local rewards = GlobalData:call("getCachedRewardData", rewardId)
        rewards = arrayToLuaTable(rewards)
        if #rewards == 0 then
            rewardIdList[#rewardIdList+1] = rewardId
        end
        if self.v_xmlData then
            local key
            for k,v in pairs(rewards) do            
                key = v.value.id.."_"..rewardId
                if self.v_xmlData[key] then
                    v.rate = self.v_xmlData[key].rate
                    v.effect = self.v_xmlData[key].effect
                    table.insert(self.v_data, v)
                end
            end
        end        
    end
    if #rewardIdList > 0 then
        self.reqRewardCount = #rewardIdList
        GlobalData:call("shared"):call("requestMultiRewardData", rewardIdList)
    end
    self.ui:setTableViewDataSource("m_tableView", self.v_data)
end


--@description: 设置列表cell尺寸
--@param : tableData,idx
--@return: width,height
function FestivalLuckyDrawPreview:cellSizeForTable(tab, idx)
    if self.v_data and self.v_data[idx+1].title then
        return 560,60
    else
        return 560,100
    end
end

function FestivalLuckyDrawPreview:onEnter(  )
    local function onGetRewardDetailBack(ref)
        local rewardId = ""
        if ref then rewardId = ref:getCString() end        
        if self.v_xmlData[rewardId] then
            self.reqRewardCount = self.reqRewardCount - 1
            if self.reqRewardCount <= 0 then
                self:setData()            
            end
        end
    end
    local handler = self:registerHandler(onGetRewardDetailBack)
    CCSafeNotificationCenter:registerScriptObserver(self, handler, "MSG_GET_REWARD_DETAIL_BACK")
end

function FestivalLuckyDrawPreview:onExit(  )
    CCSafeNotificationCenter:unregisterScriptObserver(self, "MSG_GET_REWARD_DETAIL_BACK")
end

function FestivalLuckyDrawPreview:onClickBtnClose()
    PopupViewController:call("removePopupView", self)
end

function FestivalLuckyDrawPreview:onTouchBegan(x, y)
    if touchInside(self.ui.m_sprBg, x, y) then
        return false
    end
    return true
end

function FestivalLuckyDrawPreview:onTouchMoved(x, y)
end

function FestivalLuckyDrawPreview:onTouchEnded(x, y)    
    if not touchInside(self.ui.m_sprBg, x, y) then
        self:onClickBtnClose()
    end
end

return FestivalLuckyDrawPreview