--亚特兰蒂斯boss 主界面

local AtlantisBossRaidMainView = class("AtlantisBossRaidMainView", function()
  return PopupBaseView:create()
end)

function AtlantisBossRaidMainView:create(param)
  CCLoadSprite:call("loadDynamicResourceByName", "AtlantisBossRaid_face")
  local view = AtlantisBossRaidMainView.new()
  Drequire("game.AtlantisBossRaid.view.AtlantisBossRaidMainView_ui"):create(view, 0)
  if view:initView(param) then
    return view
  end
end

function AtlantisBossRaidMainView:initView(param)
  self.ctl = require("game.AtlantisBossRaid.AtlantisBossRaidController").getInstance()
  return true
end

function AtlantisBossRaidMainView:onEnter()
  self.config = RaidSystem.getInstance():getConfigById(self.ctl.raidId)
  self:setTitleName(getLang(self.config.groupConfig.name))
  CCCommonUtilsForLua:setButtonTitle(self.ui.m_playDesBtn, getLang("52585039"))
  registerScriptObserver(self, self.updateView, "AtlantisBossRaid_UpdateInfo")
  registerScriptObserver(self, self.needClosePanel, "atlantis_close_all_panel")
end

function AtlantisBossRaidMainView:updateView()
  self.ui.m_process:setString(getLang("52585036", self.ctl.dungeonLevel)) --52585036=当前进度：第{0}层

  self.ui.m_state:stopAllActions()
  if self.ctl.curRaidState == RAID_STATE.SIGNUP_STATE then
    -- self.ui.m_state:setString(getLang("52585043")) --52585043 =准备中
    self.ui.m_vstag:setVisible(true)
    local ext = ""
    self.ui.m_state:runAction(
      cc.RepeatForever:create(cc.Sequence:create(
        cc.DelayTime:create(0.5),
        cc.CallFunc:create(function()
          ext = ext .. "."
          if string.len(ext) > 3 then
            ext = ""
          end
          self.ui.m_state:setString(getLang("52585043") .. ext)
        end)
      ))
    )
  elseif self.ctl.curRaidState == RAID_STATE.FIGHT then
    self.ui.m_state:setString(getLang("52585042")) --52585042 =进行中
    self.ui.m_vstag:setVisible(true)
  else
    self.ui.m_vstag:setVisible(false)
    self.ui.m_state:setString("")
  end

  -- --dump(self.ctl.dungeonLevel)
  local radiConfig = self.config.RaidDungeonConfig[self.ctl.dungeonLevel]
  -- --dump(radiConfig)
  local bossConfig = RaidSystem.getInstance().RaidMonsterConfig:getConfigById(radiConfig.show_res)
  local uipara = bossConfig.ui_para
  local uiparas = string.split(uipara, "|")
  local scaleValue = tonumber(uiparas[1])
  local xy = string.split(uiparas[2], ";")
  local xvalue = tonumber(xy[1])
  local yvalue = tonumber(xy[2])
  --boss头像
  self.ui.m_bossIcon:removeAllChildren()
  if bossConfig.res_type == "1" then
    local Utils = Drequire("game.formationTrain.utils.Utils")
    local smallpackname = bossConfig.smallpackname
    local skinname = bossConfig.skinname
    local actname = "dj"
    local atlasname = bossConfig.atlasname
    if not DynamicResourceController2:call("checkDynamicResource", smallpackname) then
      DynamicResourceController2:call("bringFront", smallpackname)
      -- 默认形象
    end
    local spine = Utils.createSpine(skinname, actname, atlasname)
    spine:setScale(tonumber(bossConfig.zoom))
    local points = string.split(bossConfig.effect_offset, ";")
    spine:setPosition(ccp(tonumber(points[1]), tonumber(points[2])))
    self.ui.m_bossIcon:addChild(spine)
    spine:setScale(scaleValue)
    spine:setPosition(ccp(xvalue, yvalue))
  else
    local smallpackname = bossConfig.smallpackname
    if not DynamicResourceController2:call("checkDynamicResource", smallpackname) then
      DynamicResourceController2:call("bringFront", smallpackname)
      -- 默认形象
    end

    local skins = string.split(bossConfig.skinconfig_daiji, ":")

    local skinconfig = skins[1] --bossConfig.skinconfig
    --dump( skinconfig )
    local avatarShow = Drequire("game.avatar.AvatarFaceShowView").new(skinconfig)

    avatarShow:setScale(tonumber(bossConfig.zoom))
    local points = string.split(bossConfig.effect_offset, ";")
    avatarShow:setPosition(ccp(tonumber(points[1]), tonumber(points[2])))
    self.ui.m_bossIcon:addChild(avatarShow)
    avatarShow:setScale(scaleValue)
    avatarShow:setPosition(ccp(xvalue, yvalue))
    avatarShow:setVisible(true)
    
     
  --    local actionTest = function(aminName,callback,isVisible) 
          
  --       local skins1 = string.split(aminName, ":")
  --       local skinconfig1 = skins1[1] --bossConfig.skinconfig
  --       local avatarShow1 = Drequire("game.avatar.AvatarFaceShowView").new(skinconfig1)
  --       avatarShow1:setScale(avatarShow:getScaleX() )
  --       avatarShow1:setPosition(avatarShow:getPosition() )
  --       self.ui.m_bossIcon:addChild(avatarShow1, -2 )
  --       local time = avatarShow1:getAcitonTime()
  --       avatarShow1:runAction(utils.getDelayAction(time,function ()
  --         avatarShow:setVisible(isVisible)  
  --         avatarShow:rePlayAciton()
  --         avatarShow1:removeFromParent()

  --         if callback then callback() end 

  --     end))
  --    end 

  --    self:runAction(utils.getDelayAction(2,function ()

  --     avatarShow:setVisible(false)
  --     actionTest(bossConfig.skillconfig1,function() 
  --       actionTest(bossConfig.skillconfig2,nil,true)
  --      end,false)
  -- end))


    
   
     
    
  end

  self.ui.m_bossName:setString(getLang(bossConfig.name))
  self.ui.m_des:setString(getLang(radiConfig.des))
  self.ui.m_rewardTitle:setString(getLang("52585037")) --52585037 =首通奖励

  if self.ctl.isReceive then
    self.ui.m_rewardList:setVisible(false)
    self.ui.m_rewardGet:setVisible(true)
    self.ui.m_rewardGet:setString(getLang("52585044")) --52585044 =奖励已经领取
  else
    self.ui.m_rewardList:setVisible(true)
    self.ui.m_rewardGet:setVisible(false)
    self:showRewardIcons()
  end

  self.ui.m_playBtn:setVisible(true)
  if self.ctl.curRaidState == RAID_STATE.NOT_OPEN or self.ctl.curRaidState == RAID_STATE.FIGHT_END or self.ctl.curRaidState == RAID_STATE.ACTIVITY_END then
    self.ui.m_openBtn:setVisible(true)
    self.ui.m_playBtn:setVisible(false)
    CCCommonUtilsForLua:setButtonTitle(self.ui.m_openBtn, getLang("52585038")) --52585038 =开启副本
    self.ui.m_playBtnDes:setString(getLang("52585040", "R" .. self.config.groupConfig.openmemberlv)) --52585040 =只有盟主或{0}以上领主可以开启
  else --self.ctl.curRaidState == RAID_STATE.SIGNUP_STATE then
    self.ui.m_openBtn:setVisible(false)
    self.ui.m_playBtn:setVisible(true)
    CCCommonUtilsForLua:setButtonTitle(self.ui.m_playBtn, getLang("52585046")) --52585046
    self.ui.m_playBtnDes:setString(getLang("52585041", self.config.groupConfig.opencastlelv)) --52585041 =要求领主主堡等级到达{0}
  -- else
  --   self.ui.m_playBtnDes:setString("")
  --   CCCommonUtilsForLua:setButtonTitle(self.ui.m_playBtn, getLang("52585046")) --52585046 =等待进入副本
  end
end


function AtlantisBossRaidMainView:showRewardIcons()
  local function onGetRewardDetailBack(ref)
    if not ref then
      return
    end
    local rwdId = ref:getCString()
    if rwdId == "" then
      return
    end
    if rwdId ~= self.ctl.rewardId then
      return
    end
    unregisterScriptObserver(self, "MSG_GET_REWARD_DETAIL_BACK")
    local reward = GlobalData:call("getCachedRewardData", tostring(self.ctl.rewardId))
    local rewardData = arrayToLuaTable(reward)
    self.ui:setTableViewDataSource("m_rewardList", rewardData)
  end

  local reward = GlobalData:call("getCachedRewardData", tostring(self.ctl.rewardId))
  local rewardData = arrayToLuaTable(reward)
  if rewardData ~= nil and #rewardData > 0 then
    self.ui:setTableViewDataSource("m_rewardList", rewardData)
  else
    local handler = self:registerHandler(onGetRewardDetailBack)
    CCSafeNotificationCenter:registerScriptObserver(self, handler, "MSG_GET_REWARD_DETAIL_BACK")
    GlobalData:call("requestRewardData", self.ctl.rewardId)
  end
end

function AtlantisBossRaidMainView:onExit()
  unregisterScriptObserver(self, "AtlantisBossRaid_UpdateInfo")
  unregisterScriptObserver(self, "atlantis_close_all_panel")
  CCSafeNotificationCenter:unregisterScriptObserver(self, "MSG_GET_REWARD_DETAIL_BACK")
end

function AtlantisBossRaidMainView:onPlayClick()
  self.ctl:tryOpenOrEnterRaid()
end

function AtlantisBossRaidMainView:onPlayDesClick()
  local view = Drequire("game.FestivalActivities.FestivalActivitiesExplainView"):create(
    getLang(self.config.groupConfig.explain)
  )
  PopupViewController:addPopupView(view)
end

function AtlantisBossRaidMainView:onRankClick()
  self.ctl:openRankView(self.config.groupConfig)
end

function AtlantisBossRaidMainView:needClosePanel()
    -- self:call("closeSelf")
end

return AtlantisBossRaidMainView

