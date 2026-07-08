-- @Author:fenghaibin 
-- @Date: 2021-03-03
-- @Description: 阵法狂欢特惠 reward node

local FormationBuyNode = class("FormationBuyNode", function()
    return cc.Layer:create() 
end)

function FormationBuyNode:ctor(param)
    utils.getExtendClass( "Template_ui" ):create(self,"FormationBuyNode.ccbi",0,nil,true,
    {'onBtnLock'})
    self:initCell()
    self:refresh(param)
end

function FormationBuyNode:initCell()
    --添加界面效果以及动画
    local rootPath = CCFileUtils:sharedFileUtils():getWritablePath() .. "dresource/"
    local json = rootPath .. "skinparticle/FormationBuy_face.json"
    local atlas = rootPath .. "sk_FormationBuy_face.atlas"
    if cc.FileUtils:getInstance():isFileExist(atlas) and cc.FileUtils:getInstance():isFileExist(json) then
        self.animationObj = IFSkeletonAnimation:call("create", json, atlas)
        if self.animationObj then
            self.ui.m_animNode:addChild(self.animationObj)
        end
    end
end

function FormationBuyNode:getMgrIns()
    if not self.m_mgrIns then
        self.m_mgrIns = require("game.WelfareIntegrate.FormationBuy.FormationBuyMgr").getInstance()
    end
    return self.m_mgrIns
end

function FormationBuyNode:refresh(param)
    self.m_data = param
    self.ui.m_lockBtn:setVisible(param.isUnLocking == '0')
    self.ui.m_hasGotSignNode:setVisible(self.m_data.isUnLocking == '1' and self:getMgrIns():getIsBuyLibao())
    local rwdTbl = self:getMgrIns():getRewards(param.rewardId)
    if not table.isNilOrEmpty(rwdTbl) then
        local itemData = rwdTbl.data[1]
        LibaoCommonFunc.createRewardItemInfo(itemData, self.ui.m_iconNode, 80, nil, self.ui.m_pItemLabel, nil, true, nil, {setKmg=true})
    end
end

function FormationBuyNode:showUnlockAnim(param, rewardArr)
    self.m_data = param
    self.ui.m_lockBtn:setVisible(false)
    self.animationObj:unregisterSpineEventHandler(spEventType.SP_ANIMATION_COMPLETE)
    local function callback(event)
        if event.animation == "animation" and event.type == "complete" then 
            if not table.isNilOrEmpty(rewardArr) and self:getMgrIns():getIsBuyLibao() then
                local rwdArr = luaToArray(rewardArr)
                PortActController:call("flyReward", rwdArr, true)
            end
            self.ui.m_hasGotSignNode:setVisible(self.m_data.isUnLocking == '1' and self:getMgrIns():getIsBuyLibao())
        end
    end
    self.animationObj:registerSpineEventHandler(callback, spEventType.SP_ANIMATION_COMPLETE)
    if self.animationObj then
        self.animationObj:setAnimation(0, "animation", false)
    end
end

function FormationBuyNode:onBtnLock(pSender, event )
    if utils.delayClickBtn( pSender, 1 ) then
        return
    end
    local strId = self:getMgrIns():getIsBuyLibao() and "52122119" or "52122120"
    LuaController:flyHint("", "", getLang(strId))
end

return FormationBuyNode