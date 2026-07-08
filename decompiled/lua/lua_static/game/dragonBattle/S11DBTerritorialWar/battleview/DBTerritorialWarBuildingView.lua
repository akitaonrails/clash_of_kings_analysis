--[[********************************************************************************************
 ***                                        COK - 巨龙领土战                                   ***
 ***********************************************************************************************
 *                                                                                             *
 *                                    可攻打占领的建筑面板                                        *
 *                                                                                             *
 *---------------------------------------------------------------------------------------------*
 *                                                                                             *
 * - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - ]]

local DBTerritorialWarBaseView = Drequire("game.dragonBattle.S11DBTerritorialWar.battleview.DBTerritorialWarBaseView")
local DBTerritorialWarBuildingView = class("DBTerritorialWarBuildingView", DBTerritorialWarBaseView) 

 --[[********************************************************************************************
 * setRewardNum -- 设置奖励数量，用于文本显示                                                      *
 *                                                                                             *
 *=============================================================================================]]
function DBTerritorialWarBuildingView:setRewardNum(n)
    self.ui.m_num:setString("+"..n)
end

 --[[********************************************************************************************
 * setProgress -- 设置当前进度条从0-100% 所需要的时间和下一次激励时间戳                                *
 *                进度条会根据两个参数，计算出当前进度，并开启定时器，实时更新进度                        *
 *                                                                                             *
 * PARAM:                                                                                      *
 *       occupyRewardTime 单次奖励的时间，也是进度条 0 - 100% 所需的整体时间                          *
 *       calcScoreTime    下一次奖励的时间戳                                                      *
 *                                                                                             *
 *=============================================================================================]]
function DBTerritorialWarBuildingView:setProgress(occupyRewardTime, calcScoreTime)
    self.ui.m_progressNode:setVisible( true  )
    self.ui.m_odes2:setVisible(        false )

    if calcScoreTime ~= 0 then 
        self.occupyRewardTime = occupyRewardTime
        self.leftTime = occupyRewardTime - (calcScoreTime - getTimeStamp())
        if self.leftTime < 0 then 
            self.leftTime = 0
        end
        self.ui.m_progressBar:setScaleX( self.leftTime / self.occupyRewardTime )
        self.entry = scheduleLuaScriptFunc(self, self.updateProgress)
    end
end

 --[[********************************************************************************************
 * updateProgress -- 根据时间 更新进度条                                                          *
 *                                                                                             *
 *=============================================================================================]]
function DBTerritorialWarBuildingView:updateProgress()
    self.leftTime = self.leftTime + 1
    if self.leftTime > self.occupyRewardTime then 
        self.leftTime = 0
    end
    self.ui.m_progressBar:setScaleX( self.leftTime / self.occupyRewardTime )
end

 --[[********************************************************************************************
 * onExit -- onExit生命周期                                                                      *
 *                                                                                             *
 *=============================================================================================]]
function DBTerritorialWarBuildingView:onExit()
    if self.entry then
        unscheduleLuaScriptFunc(self.entry)
        self.entry = nil
    end
end

 --[[********************************************************************************************
 * setDesWithName -- 设置描述文本，此操作隐藏进度条                                                 *
 *                                                                                             *
 *=============================================================================================]]
function DBTerritorialWarBuildingView:setDesWithName(str)
    self.ui.m_odes2:setVisible(        true  )
    self.ui.m_odes2:setString(         str   )
    self.ui.m_progressNode:setVisible( false )
end

 --[[********************************************************************************************
 * setFuncButtonText -- 设置下方按钮文本                                                          *
 *                                                                                             *
 *=============================================================================================]]
function DBTerritorialWarBuildingView:setFuncButtonText(str)
    self.ui.m_funcBtn:setVisible(true)
    CCCommonUtilsForLua:setButtonTitle(self.ui.m_funcBtn, str)
end

 --[[********************************************************************************************
 * setOccupyInfo -- 设置当前建筑占领信息                                                          *
 *                                                                                             *
 *=============================================================================================]]
function DBTerritorialWarBuildingView:setOccupyInfo(data)
    --玩家头像
    self.ui.m_userAvatar:removeAllChildren()
	local head     = data.pic or "g044"
	head           = head .. ".png"
	local uid      = data.uid
	local picVer   = data.picVer
	local picfraId = data.picfraId
	local picSpr   = CCCommonUtilsForLua:call("makeUserHeadIcon", uid, head, picfraId, picVer, 60)
	self.ui.m_userAvatar:addChild(picSpr)

    --玩家姓名，积分
    self.ui.m_userName:setString(data.userName)
    self.ui.m_score:setString(data.score)

    --玩家阵营
    if data.team == "red" then 
        self.ui.m_teamIcon:setSpriteFrame(CCLoadSprite:call("getSF", "redteamIcon.png"))
        self.ui.m_teamName:setString(getLang("52525289")) --52525289=混沌阵营
    else
        self.ui.m_teamIcon:setSpriteFrame(CCLoadSprite:call("getSF", "blueteamIcon.png"))
        self.ui.m_teamName:setString(getLang("52525290")) --52525290=守序阵营
    end
end

return DBTerritorialWarBuildingView