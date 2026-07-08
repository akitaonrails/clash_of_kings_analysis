
local  WorshipActivityController =  require("game.activity.Worship.WorshipActivityController").getInstance()

local WorshipActivity = class("WorshipActivity",cc.Node)

 WorshipActivity.animationObj=nil

 local default_ccb_ui = "game.activity.Worship.WorshipActivity_ui"
 function WorshipActivity:create(viewSize)
     local view = WorshipActivity.new(viewSize)
     if view:initView() then return view end
 end

function WorshipActivity:ctor(viewSize)
    Drequire(default_ccb_ui):create(self,0,viewSize)

end

function WorshipActivity:onEnter()

    CCCommonUtilsForLua:setButtonTitle(self.ui.m_btnCall, getLang("52575285")) 
    CCCommonUtilsForLua:setButtonTitle(self.ui.m_btnSacrifice, getLang("52575289"))
end

function WorshipActivity:initView()

    self.tblData = {}
    
    self.ui.m_titleLabel:setString(getLang("52575288"))
    self.ui.m_titleLabel:setVisible(false)
    self:updateStateUI(false)
    utils.requestServer("eidDrummer.data", nil, nil, function ( tbl )
        -- local tbl = dictToLuaTable(tbl)
        self.tblData = {
            isWorship = tbl.isWorship == "0",--1是已参拜，0是未参拜
            --multiple = tbl.multiple
        } 
        self.ui.m_btnCall:setVisible(self.tblData.isWorship)
        
        
         if GlobalDataCtr.checkIsGreenServer() then
            self.ui.m_btnSacrifice:setVisible(false)
         else 
            self.ui.m_btnSacrifice:setVisible(not self.tblData.isWorship)
         end  

        if not self.tblData.isWorship then 
            self:initAction()
          --  self.ui.m_pNodeSpriteView:setVisible(true)
        else 
            self.ui.m_pNodeSpriteView:setVisible(true)
        end 
       
    end )
    
  
   return true
end


function  WorshipActivity:initAction()
    -- body
    local dpath = cc.FileUtils:getInstance():getWritablePath() .. "dresource/"
    local json = dpath .. "worship_dagu.json"
    local atlas = dpath .. "sk_worship_dagu.atlas"
    if GlobalDataCtr.checkIsGreenServer() then
         json = dpath .. "worship_dagujiu.json"
         atlas = dpath .. "sk_worship_dagujiu.atlas"
    end 
    local animationName = "2_loop"
    local aniScale = 1.0
    self.animationObj = IFSkeletonAnimation:call("create", json, atlas)
    if nil ~= self.animationObj then
        self.animationObj:setToSetupPose()
        self.animationObj:setAnimation(0, animationName, true)
        self.ui.m_animNode:addChild(self.animationObj)
    end
    if not GlobalDataCtr.checkIsGreenServer() then
        self:updateStateUI(true)
    end 
end

function WorshipActivity:updateStateUI(flag)
    self.ui.m_titleLabel:setVisible(flag)
  --  self.ui.m_pLableBg:setVisible(flag)
    -- self.ui.m_pImge20:setVisible(flag)
end 


function  WorshipActivity:playAction()
    
    local dpath = cc.FileUtils:getInstance():getWritablePath() .. "dresource/"
    local json = dpath .. "worship_dagu.json"
    local atlas = dpath .. "sk_worship_dagu.atlas"

    if GlobalDataCtr.checkIsGreenServer() then
        json = dpath .. "worship_dagujiu.json"
        atlas = dpath .. "sk_worship_dagujiu.atlas"
   end 

    local animationName = "1_ani"
    local aniScale = 1.0
    self.animationObj = IFSkeletonAnimation:call("create", json, atlas)
    if nil ~= self.animationObj then
        self.animationObj:setToSetupPose()
        self.animationObj:setAnimation(0, animationName, false)
        self.ui.m_animNode:addChild(self.animationObj)
    end
    
    self.ui.m_titleLabel:setOpacity(0)
    self.ui.m_titleLabel:setVisible(true)
    local fade_in = cc.FadeIn:create(0.55)
    local delay = cc.DelayTime:create(1.5)

    local function callback()

        if self.rewardArr then 
            createTableFlyReward(self.rewardArr)
        end 
        
    end
    local callFunc = cc.CallFunc:create(callback)
   
    if GlobalDataCtr.checkIsGreenServer() then
        self.ui.m_titleLabel:runAction(cc.Sequence:create(delay,callFunc))
    else 
        self.ui.m_titleLabel:runAction(cc.Sequence:create(delay,fade_in,callFunc))
    end 
  
   
end 


function WorshipActivity:onClickTip()
   -- LuaController:call("showFAQ","45330")
    -- local tbl = {}
     local textId =   GlobalDataCtr.checkIsGreenServer() and "52575292" or "52575284"
    -- tbl["content"] =  getLang(textId)
    -- tbl["title"] = getLang("108730")
    local view = Drequire("game.FestivalActivities.FestivalActivitiesExplainView"):create(getLang(textId))
    PopupViewController:addPopupView(view)
    -- local view = Drequire("game.CommonPopup.CommonPopView"):create(tbl)
    -- PopupViewController:addPopupView(view)
end 
function WorshipActivity:onClickBtnCall()
    self.funbuildOpen = FunBuildController:call("isFunBuildOpen", FUN_BUILD_HIGHTECH)
    if not GlobalDataCtr.checkIsGreenServer() and not self.funbuildOpen then
        CCCommonUtilsForLua:call("flyHint", "", "", getLang("52665606"))--先解锁贤者之塔
        return
    end 

    if self.tblData.isWorship == false then
        CCCommonUtilsForLua:call("flyHint", "", "", getLang("52575173"))
        return
    end

    utils.requestServer("eidDrummer.worship", nil, nil, function ( tbl )
        -- local tbl = dictToLuaTable(tbl)
       -- if tbl.worshipResult == "1" then
            self.tblData.isWorship = false
            self.ui.m_btnCall:setVisible(self.tblData.isWorship)
            if GlobalDataCtr.checkIsGreenServer() then
                self.ui.m_btnSacrifice:setVisible(false)
             else 
                self.ui.m_btnSacrifice:setVisible(not self.tblData.isWorship)
             end  
            self.rewardArr = tbl.rewardArr
            self.ui.m_pNodeSpriteView:setVisible(false)
            self:playAction()

            
            local sserverId = PlayerInfoController:getSelfServerId()
            LogController:sendBiEvent("BI_RAMADAN_ACTIVITY_DRUM_KNOCK", {serverId = sserverId, uid = PlayerInfoController:getUid(), time=getTimeStamp()})

       -- end
    end )
    
    
    -- --服务器打点id
    -- local sserverId = PlayerInfoController:getSelfServerId()
    -- LogController:sendBiEvent("SFworship", {serverId = sserverId, uid = PlayerInfoController:getUid(), time=getTimeStamp()})
end

function WorshipActivity:onClickBtnSacrifice()
    --服务器id
    if self.tblData.isWorship  then
        CCCommonUtilsForLua:call("flyHint", "", "", getLang("52575172"))
        return
    end
     
    local sserverId = PlayerInfoController:getSelfServerId()
    LogController:sendBiEvent("BI_RAMADAN_ACTIVITY_DRUM_DONATE", {serverId = sserverId, uid = PlayerInfoController:getUid(), time=getTimeStamp()})
    
    -- 研习
    local HighTechBookView = Drequire("game.HighTech.HighTechView")
    local view = HighTechBookView.create()
    PopupViewController:call("addPopupInView", view)
end

return WorshipActivity