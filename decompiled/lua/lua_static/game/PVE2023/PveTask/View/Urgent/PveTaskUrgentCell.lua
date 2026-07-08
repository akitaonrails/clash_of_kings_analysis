---------------------------------------------------------------------------------------------
-- 模块 : COK - PVE 
-- 描述 : PVE 联盟任务视图类Cell
---------------------------------------------------------------------------------------------
local PveTaskUrgentCell = class("PveTaskUrgentCell", cc.TableViewCell)
---------------------------------------------------------------------------------------------
-- ctor -- 构造函数
---------------------------------------------------------------------------------------------
function PveTaskUrgentCell:ctor()
	utils.getExtendClass( "Template_ui" ):create(self,"PveTaskUrgentCell.ccbi",0,viewSize,true,{
        'onClickGet'
    })
    self.m_pveTaskMgr = PveTaskMgr.getInstance()
    self.m_query = self.m_pveTaskMgr:getTaskQuery()
end
---------------------------------------------------------------------------------------------
-- refreshCell -- 刷新数据
---------------------------------------------------------------------------------------------
function PveTaskUrgentCell:refreshCell(info, idx)
    self.m_info = info
    self.m_idx = idx
    self.ui.m_nodeCell1:setVisible(info.cellType == 1)
    self.ui.m_nodeCell2:setVisible(info.cellType == 2)
    if info.cellType == 2 then
        return
    end
    local config = self.m_query:getLocalPveTaskNewInfo(info.taskId)
    self.m_config = config
    local curNum = atoi(info.num) < atoi(config.num) and info.num or config.num
    self.ui.m_proTxt:setString(curNum .. '/' .. config.num)
    self.ui.m_resultTxtDes:setString(getLang(config.desc, config.num,config.para1,config.para2))
    self.ui.m_name:setString(getLang(config.name))
    self.endTime = info.endTime/1000
    self:updateTime()
    -- 设置颜色
    local color = atoi(info.num) >= atoi(config.num) and cc.c3b(188,188,188) or cc.c3b(137,137,137)
    self.ui.m_name:setColor(cc.c3b(249,255,97))
    self.ui.m_time:setColor(cc.c3b(213,43,43))
    self.ui.m_resultTxtDes:setColor(color)
    self.ui.m_proTxt:setColor(color)
    -- 设置按钮状态
    self.ui.m_redDot:setVisible(false)
    if info.state == '2' then
        self.ui.m_btnGet:setEnabled(false)
        CCCommonUtilsForLua:setButtonTitle(self.ui.m_btnGet, getLang("9461630")) -- 9461630=已领取
    elseif info.state == '1' then
        self.ui.m_btnGet:setEnabled(true)
        CCCommonUtilsForLua:setButtonTitle(self.ui.m_btnGet, getLang("9461629")) -- 9461629=领取
        self.ui.m_redDot:setVisible(true)
    else
        if config.goType and isInPve2023ServerNow() then
            self.ui.m_btnGet:setEnabled(true)
            CCCommonUtilsForLua:setButtonTitle(self.ui.m_btnGet, getLang("9461628"))-- 9461628=前往
        else
            self.ui.m_btnGet:setEnabled(false)
            CCCommonUtilsForLua:setButtonTitle(self.ui.m_btnGet, getLang("9461629")) -- 9461629=领取
            -- CCCommonUtilsForLua:setSpriteGray(self.ui.m_btnGet, true)
        end
       
    end
    self.m_rewards = config.reward
    --self:checkRewardIds()
    self:showRewards()
end
---------------------------------------------------------------------------------------------
-- showRewards -- 显示奖励
---------------------------------------------------------------------------------------------
function PveTaskUrgentCell:showRewards()
    -- 奖励预览
    XEvtTimer:getRewardById(self.m_rewards, function(rwdData)
        local data = {}
        if rwdData == nil then 
            return
        end
        for _, item in pairs(rwdData) do
           table.insert(data, 1, {
               type = item.type,
               value = {
                   itemId = item.value.id,
                   num = item.value.num,
               }
           })
        end
        if atoi(self.m_config.exp) > 0 then
            table.insert(data, 1, {
                type = RewardTypeConfig.R_GOODS,
                value = {
                    itemId = '36012557',
                    num = self.m_config.exp,
                }
            })
            table.sort(data, function(d1, d2)
                local data1 = tonumber(d1.value.itemId)
                local data2 = tonumber(d2.value.itemId)
                return data1 > data2
            end)
        end
       self.ui.m_iconNode:removeAllChildren()
       local n1 = utils.getMultiRewardNode(data, { 450, "icon_kuang.png", 70, 100, 1, {cc.c3b(255, 255, 255), 11}, 6})
       self.ui.m_iconNode:addChild(n1)
   end)
   registerScriptObserver(self, self.showRewards, MSG_GET_REWARD_DETAIL_BACK)
end
---------------------------------------------------------------------------------------------
-- checkRewardIds -- 检索奖励
---------------------------------------------------------------------------------------------
function PveTaskUrgentCell:checkRewardIds()
   local rewardArr = {}
   local rwd = GlobalData:call("getCachedRewardData", self.m_rewards)
   local rwdData = arrayToLuaTable(rwd)
   if #rwdData == 0 then
       table.insert(rewardArr,self.m_rewards)
   end
   if #rewardArr > 0 then
       registerScriptObserver(self, self.showRewards, MSG_GET_REWARD_DETAIL_BACK)
       GlobalData:call("shared"):call("requestMultiRewardData", rewardArr)
    else
        self:showRewards()
   end
end
-- 获取任务数据
function PveTaskUrgentCell:getData()
    return self.m_info
end
-- 设置任务倒计时
function PveTaskUrgentCell:setTime(endTime)
    self.ui.m_time:setString(endTime)
end
---------------------------------------------------------------------------------------------
-- onClickGet -- 点击领取按钮
---------------------------------------------------------------------------------------------
function PveTaskUrgentCell:onClickGet()
    if self.m_info.state == '1' then
        PveTaskMgr.getInstance():getTaskCommod():reqPveTaskReward(3, self.m_info.taskId)
    else
        PopupViewController:call("removeAllPopupView")
        local config = self.m_query:getLocalPveTaskNewInfo(self.m_info.taskId)
        CCCommonUtilsForLua.jumpToTarget(config.goType, config.goItemId)
    end
end

function PveTaskUrgentCell:updateTime()
    if self.endTime then
        local time = self.endTime - getWorldTime()
        if time > 0 then
            self.ui.m_time:setString(CC_SECTOA(time))
        else
            self.ui.m_time:setString(getLang("108805"))
            postNotification("MSG_UPDATE_PVE_URGENT_TASK")
        end
        self.ui.m_timeSp:setPositionX(self.ui.m_time:getPositionX() - self.ui.m_time:getContentSize().width )
    end
end

function PveTaskUrgentCell:onEnter()
    self.entry = tonumber(self:getScheduler():scheduleScriptFunc(function(dt)
        self:updateTime(dt)
    end, 1, false))
end

function PveTaskUrgentCell:onExit()
    if  self.entry then
        self:getScheduler():unscheduleScriptEntry(self.entry)
        self.entry = nil
    end
end

return PveTaskUrgentCell
