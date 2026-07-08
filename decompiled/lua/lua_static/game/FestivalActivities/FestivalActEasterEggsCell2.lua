-- @Author: haoyanwei
-- @Date:   2020-03-26 18:26:16
-- @Last Modified by:   haoyanwei
-- @Last Modified time: 2020-04-01 14:36:43
-- 复活节彩蛋下边cell
local FestivalActEasterEggsCtr = require('game.FestivalActivities.FestivalActEasterEggsCtr')
local FestivalActEasterEggsCell2 = class('FestivalActEasterEggsCell2', cc.Node)

function FestivalActEasterEggsCell2:create(  )
	local cell = FestivalActEasterEggsCell2.new()
	CCBLoadFile('FestivalActEasterEggsCell2', cell)
	cell:initView()
	return cell
end

function FestivalActEasterEggsCell2:initView(  )
	--初始化
    self.controller = FestivalActEasterEggsCtr:getInstance()
	local function onNodeEvent(event)
        if event == "enter" then
            self:onEnter()
        elseif event == "exit" then
            self:onExit()
        end
    end
    self:registerScriptHandler(onNodeEvent)
    CCCommonUtilsForLua:setButtonTitle(self.m_btnPlace, getLang('681786'))--681786=放置
    CCCommonUtilsForLua:setButtonTitle(self.m_btnGet, getLang('681785'))--681785=获取
end
function FestivalActEasterEggsCell2:getEggNode(  )
    return self.m_iconSpNode
end
--[[
itemId道具id
maxNum最大帮助次数
]]
function FestivalActEasterEggsCell2:refreshCell( info, idx )
	-- 刷新的方法
    self.m_info = info
	local itemId = info.itemId
	local itemData = {
        type = 0,
        itemId = itemId,
    }
    LibaoCommonFunc.createDataItemTouchNode({
                itemData = itemData,
                iconNode = self.m_iconSpNode,
                iconSize = 75,
                beTouch = true,   --默认可以触摸
                touchParentNode = self.m_sprBound,
                })
    local toolInfo = ToolController:call("getToolInfoForLua", atoi(itemId))
    if toolInfo then
        local num = toolInfo:call("getCNT")
        self.m_iconNumLabel:setString(num)
        if num>0 then
            self.m_btnPlace:setEnabled(true)
            self.m_btnPlace:setVisible(true)
            self.m_btnGet:setVisible(false)
        else
            self.m_btnPlace:setVisible(false)
            self.m_btnGet:setVisible(true)
        end
    end
end

function FestivalActEasterEggsCell2:onClickPlace(  )
	-- 放置
    local activityId = self.controller:getActivityId()
    local index = self.controller:findEmptyIdx()
    if index == -1 then
        --681787=没有空位啦
        LuaController:flyHint("", "", getLang('681787'))
    else    
        self.m_btnPlace:setEnabled(false)
        local itemId = self.m_info.itemId
        self.controller:reqPlaceEggs(activityId, index, itemId)
    end
end

function FestivalActEasterEggsCell2:onClickGet(  )
	-- 获取
    local needItemId = self.m_info.itemId
    local ItemGetMethodView = Drequire("game.CommonPopup.ItemGetMethodView")
    PopupViewController:call("addPopupView", ItemGetMethodView:create(needItemId))
end

function FestivalActEasterEggsCell2:updateNumber(  )
    -- 刷新数量
    local itemId = atoi(self.m_info.itemId)
    if itemId > 0 then
        local tinfo = ToolController:call("getToolInfoForLua", itemId)
        if tinfo == nil then
            return
        end
        local count = tinfo:call("getCNT")
        self.m_iconNumLabel:setString(count)
        if count>0 then
            self.m_btnPlace:setEnabled(true)
            self.m_btnPlace:setVisible(true)
            self.m_btnGet:setVisible(false)
        else
            self.m_btnPlace:setVisible(false)
            self.m_btnGet:setVisible(true)
        end
    end
end

function FestivalActEasterEggsCell2:onEnter(  )
	registerScriptObserver(self,self.updateNumber, MSG_TOOL_CHANGE)
end

function FestivalActEasterEggsCell2:onExit(  )
	unregisterScriptObserver(self, MSG_TOOL_CHANGE)
end

return FestivalActEasterEggsCell2