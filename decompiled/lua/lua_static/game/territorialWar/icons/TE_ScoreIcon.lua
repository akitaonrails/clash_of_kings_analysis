--[[********************************************************************************************
 ***                                        COK - 领土战                                      ***
 ***********************************************************************************************
 *                                                                                             *
 *                                          勇士积分图标 废弃                                     *
 *                                                                                             *
 *---------------------------------------------------------------------------------------------*
 *                                                                                             *
 * - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - ]]

 local TE_ScoreIcon = class("TE_ScoreIcon", Drequire("game.UIComponent.CommonTouchScaleNode"))

 --[[********************************************************************************************
 * create -- 创建视图                                                                            *
 *                                                                                             *
 *=============================================================================================]]
 function TE_ScoreIcon.create(nodeSize, contentSize)
     local view = TE_ScoreIcon.new(nodeSize)
     if view:initView(nodeSize, contentSize) then
         return view
     end
 
     return false
 end
 
 --[[********************************************************************************************
 * initView -- 初始化试图                                                                        *
 *                                                                                             *
 *=============================================================================================]]
 function TE_ScoreIcon:initView(nodeSize, contentSize)  --view初始化函数
     self:setContentSize(nodeSize)
     local halfWidth  = nodeSize.width*0.5
     local halfHeight = nodeSize.height*0.5
     --背景
     local bg = CCLoadSprite:createSprite("new_iconBg.png")
     bg:setPosition(halfWidth, halfHeight)
     bg:setScale(0.8)
     self:addChild(bg)
 
     --图标
     local icon = CCLoadSprite:createSprite("dragonInfoBtn.png")
     icon:setPosition(halfWidth, halfHeight)
     icon:setScale(0.9)
     self:addChild(icon)
 
     self:updateView()
     return true
 end
 
--[[********************************************************************************************
* onSceneChanged -- 场景变化时调用                                                               *
*                                                                                             *
*=============================================================================================]]
 function TE_ScoreIcon:onSceneChanged(sceneId)
     self:updateView()
     TerritorialWarController.getInstance():getCarriageInfo()
 end
 
--[[********************************************************************************************
* updateView -- 更新视图，只有在战场地图内才显示                                                    *
*                                                                                             *
*=============================================================================================]]
 function TE_ScoreIcon:updateView()
     self:setVisible(SceneController:call("getCurrentSceneId") == SCENE_ID_WORLD)
 end
 
--[[********************************************************************************************
* touchEvent -- 点击打开 积分面板                                                                *
*                                                                                             *
*=============================================================================================]]
 function TE_ScoreIcon:touchEvent()
    TerritorialWarController.getInstance():openScoreInfoWindow()
 end
 
 return TE_ScoreIcon