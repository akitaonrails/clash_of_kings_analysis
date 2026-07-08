--[[********************************************************************************************
 ***                                        COK - 巨龙领土战                                   ***
 ***********************************************************************************************
 *                                                                                             *
 *                                          建筑面板 基类                                        *
 *                                                                                             *
 *---------------------------------------------------------------------------------------------*
 *                                                                                             *
 * - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - ]]

local DBTerritorialWarBaseView = class("DBTerritorialWarBaseView", function() 
    return PopupBaseView:create() 
end)

 --[[********************************************************************************************
 * setTitle -- 设置标题                                                                          *
 *                                                                                             *
 *=============================================================================================]]
function DBTerritorialWarBaseView:setTitle(langId)
    self.ui.m_title:setString( getLang(langId) )
end

 --[[********************************************************************************************
 * setDes -- 设置描述文本                                                                         *
 *           如当前建筑物占领信息，在中央显示 “无占领部队”                                             *
 *                                                                                             *
 *=============================================================================================]]
function DBTerritorialWarBaseView:setDes(str)
    if self.occupyState then 
        self.ui.m_odes1:setString( str )
    else 
        self.ui.m_ndes1:setString( str )
        self.ui.m_ndes2:setString(getLang("52525318")) --52525318=无占领部队
    end
end

 --[[********************************************************************************************
 * onInfoClick -- 点击打开信息面板                                                                *
 *                面板的内容来自 子类 重写的 getInfoData方法                                        *
 *                                                                                             *
 *=============================================================================================]]
function DBTerritorialWarBaseView:onInfoClick()
    local view = Drequire("game.dragonBattle.S11DBTerritorialWar.battleview.DBTerritorialWarInfoView"):create(self:getInfoData())
	PopupViewController:addPopupView(view)
end

 --[[********************************************************************************************
 * setOccupy -- 设置是否有占领状态                                                                *
 *                                                                                             *
 *=============================================================================================]]
function DBTerritorialWarBaseView:setOccupy(occupy)
    self.occupyState = occupy
    self.ui.m_neutralityNode:setVisible(not occupy)
    self.ui.m_occupyNode:setVisible(occupy)
end

 --[[********************************************************************************************
 * setBuildingLog -- 设置详情记录                                                                *
 *                                                                                             *
 *=============================================================================================]]
 function DBTerritorialWarBaseView:setBuildingLog(clickLog)
    self.buildingLogState = clickLog
    if clickLog then
        self.ui.m_neutralityNode:setVisible(false)
        self.ui.m_occupyNode:setVisible(false)
    else
        self:setOccupy(self.occupyState)
    end
    self.ui.m_bLogNode:setVisible(clickLog)
end

 --[[********************************************************************************************
 * activeTouchLayer -- 设置空白触摸区域，主要用于关闭窗口                                            *
 *                                                                                             *
 *=============================================================================================]]
function DBTerritorialWarBaseView:activeTouchLayer()
    local function onTouch(eventType, x, y)  
        if eventType == "began" then  
            return self:onTouchBegan(x, y)  
        elseif eventType == "moved" then  
        else  
            return self:onTouchEnded(x, y)  
        end
    end
    self.ui.m_touchlayer:setTouchEnabled(true)
    self.ui.m_touchlayer:registerScriptTouchHandler(onTouch)
	self.ui.m_touchlayer:setSwallowsTouches(false)
end

 --[[********************************************************************************************
 * onTouchBegan -- onTouchBegan                                                                *
 *                                                                                             *
 *=============================================================================================]]
function DBTerritorialWarBaseView:onTouchBegan(x, y)
	if (isTouchInside(self.ui.m_touchlayer, x, y)) then
		self.m_touchPoint = ccp(x, y)
		return true
	end

    return false
end

 --[[********************************************************************************************
 * onTouchEnded -- onTouchEnded                                                                *
 *                                                                                             *
 *=============================================================================================]]
function DBTerritorialWarBaseView:onTouchEnded(x, y)
    if (ccpDistance(self.m_touchPoint, ccp(x, y)) > 10 or isTouchInside(self.ui.m_touchlayer2, x, y)) then 
        return 
    end
	self:call("closeSelf")
end

 --[[********************************************************************************************
 * getInfoData -- 信息面板的数据 子类重写                                                          *
 *                在 onInfoClick 方法中被调用                                                     *
 *                                                                                             *
 *=============================================================================================]]
function DBTerritorialWarBaseView:getInfoData()
    --子类重写
end

return DBTerritorialWarBaseView