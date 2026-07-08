--[[********************************************************************************************
 ***                                        COK - 巨龙领土战                                   ***
 ***********************************************************************************************
 *                                                                                             *
 *                                            勇士积分 cell                                     *
 *                                                                                             *
 *---------------------------------------------------------------------------------------------*
 *                                                                                             *
 * - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - ]]

local DBTerritorialWarScoreCell = class("DBTerritorialWarScoreCell", function ()
	return cc.Layer:create()
end)

 --[[********************************************************************************************
 * create -- 创建视图                                                                            *
 *                                                                                             *
 *=============================================================================================]]
function DBTerritorialWarScoreCell:create()
	local view = DBTerritorialWarScoreCell.new()
	Drequire("game.dragonBattle.S11DBTerritorialWar.battleview.score.DBTerritorialWarScoreCell_ui"):create(view, 0)
	return view
end

 --[[********************************************************************************************
 * refreshCell -- 刷新                                                                          *
 *                数据中type区分两种类型数据                                                       *
 *                type 1 mvp类型，位于列表第一列                                                   *
 *                type 2 普通类型，位于各自阵营列                                                  *
 *                                                                                             *
 *=============================================================================================]]
function DBTerritorialWarScoreCell:refreshCell(info, idx)
    self.data = info
    if info.type == 1 then
        self:refreshType1(info)
    elseif info.type == 2 then 
        self:refreshType2(info)
    end
end

 --[[********************************************************************************************
 * refreshType1 -- 刷新 MVP 数据 （第一列）                                                        *
 *                                                                                             *
 *=============================================================================================]]
function DBTerritorialWarScoreCell:refreshType1(info)
    self.ui.m_scoreLabel:setPositionX( 562        )
    self.ui.m_mvpLabel:setString(      info.mvp   )
    self.ui.m_campLabel:setString(     info.camp  )
    self.ui.m_mvpLabel:setVisible(     true       )
    self.ui.m_scoreLabel:setString(    info.score )
    self.ui.m_switchBtn:setVisible(    false      )
    self.ui.m_blueBg:setVisible(       info.campColor == "blue"       )
    self.ui.m_redBg:setVisible(        not (info.campColor == "blue") )
    self.infoSwitch = self.data.open
    self:updateUI()
end
 --[[********************************************************************************************
 * refreshType1 -- 刷新 普通数据                                                                 *
 *                 如果当前条目是玩家自己，则文本颜色改为黄色                                         *
 *                                                                                             *
 *=============================================================================================]]
function DBTerritorialWarScoreCell:refreshType2(info)
    self.ui.m_scoreLabel:setPositionX(    500        )
    self.ui.m_campLabel:setString(        info.name  )
    self.ui.m_scoreLabel:setString(       info.score )
    self.ui.m_mvpLabel:setVisible(        false      )
    self.ui.m_switchBtn:setVisible(       true       )
    self.ui.m_infoGroup:setVisible(       self.infoSwitch )
    self.ui.m_buildingNumLabel:setString( getLang("52525294", info.buildingNum)  )
    self.ui.m_killNumLabel:setString(     getLang("52525295",info.killNum )      )
    self.ui.m_defenseNumLabel:setString(  getLang("52525296",info.defenseNum )   )

    self.ui.m_blueBg:setVisible( info.campColor == "blue"       )
    self.ui.m_redBg:setVisible(  not (info.campColor == "blue") )

    if GlobalData:call("getPlayerInfo"):getProperty("name") == info.name then 
        self.ui.m_campLabel:setColor(cc.c3b(255, 255, 0))
        self.ui.m_scoreLabel:setColor(cc.c3b(255, 255, 0))
    else
        self.ui.m_campLabel:setColor(cc.c3b(255, 255, 255))
        self.ui.m_scoreLabel:setColor(cc.c3b(255, 255, 255))
    end

    self:setContentSize( cc.size(640, 110) )
    self.ui.m_switchArrow:setRotation( 0 )
    self.ui.m_type1Node:setPositionY(  0 )
    self.infoSwitch = false
    self.infoSwitch = self.data.open
    self:updateUI()
end

 --[[********************************************************************************************
 * onSwitchInfo -- 切换展开和折叠状态                                                              *
 *                                                                                             *
 *=============================================================================================]]
function DBTerritorialWarScoreCell:onSwitchInfo()
    if self.data.canOpen == false then 
        return 
    end
    self.infoSwitch = not self.infoSwitch
    self.data.open  = self.infoSwitch
    self:updateUI()
    CCSafeNotificationCenter:postNotification("MSG_DBTERRITORIALWAR_SOURCE_HEIGHT_CHANGE")
end

 --[[********************************************************************************************
 * updateUI -- 更新，根据展开和折叠状态不同，设置不同尺寸和位置                                         *
 *                                                                                             *
 *=============================================================================================]]
function DBTerritorialWarScoreCell:updateUI()
    self.ui.m_infoGroup:setVisible(self.infoSwitch)
    if self.infoSwitch then 
        self.ui.m_switchArrow:setRotation(90)
        self:setContentSize(cc.size(640, 150))
        self.ui.m_type1Node:setPositionY(40)
    else
        self.ui.m_switchArrow:setRotation(0)
        self:setContentSize(cc.size(640, 110))
        self.ui.m_type1Node:setPositionY(0)
    end
end

return DBTerritorialWarScoreCell