local SakuraTreeBlessNode = class("SakuraTreeBlessNode", Drequire("game.FestivalActivities.FestivalActivitiesBlessNode"))

local ccb_ui = "game.activity.SakuraTree.SakuraTreeBlessNode_ui"

function SakuraTreeBlessNode:create()
    local node = SakuraTreeBlessNode.new()
    if node:initNode() then
        return node
    end
end

function SakuraTreeBlessNode:initNode()
    return true
end

function SakuraTreeBlessNode:initBase()
    self:changeBg()
    CCCommonUtilsForLua:setButtonTitle(self.ui.m_giveBtn, getLang("4515001")) -- 4515001=赠送
    CCCommonUtilsForLua:setButtonTitle(self.ui.m_blessBtn, getLang("4515004")) -- 4515004=祈福
    CCCommonUtilsForLua:setButtonTitle(self.ui.m_plantBtn, getLang("4515002")) -- 4515002=种植
end

function SakuraTreeBlessNode:changeBg()
    self.ui.m_bgNode:removeAllChildren()
    local bg = CCLoadSprite:createSprite("BG_Samurai_ad_1.png")
    self.ui.m_bgNode:addChild(bg)
    bg:setScale(1.07)
end

function SakuraTreeBlessNode:reqData()
    SakuraTreeController:sakuraActivityInfoCmd()
end

function SakuraTreeBlessNode:updateUI()
    self.m_info = SakuraTreeController:getActivityInfo()
    self.m_treeInfo = self.m_info.sakuraTree
    self.m_config = self.m_info.config
    self.m_status = atoi(self.m_treeInfo.treeStatus)
    -- spine 动画
    self:addSakuraTreeAni()
    -- botton 状态
    if self.m_status == -1 or self.m_status == 0 then
        self.ui.m_giveBtn:setEnabled(false)
        self.ui.m_blessBtn:setEnabled(false)
    elseif self.m_status == 1 then
        self.ui.m_giveBtn:setEnabled(true)
        self.ui.m_blessBtn:setEnabled(false)
        CCCommonUtilsForLua:setButtonTitle(self.ui.m_plantBtn, getLang("106228")) -- 106228=前往
    elseif self.m_status == 2 then
        self.ui.m_giveBtn:setEnabled(true)
        self.ui.m_blessBtn:setEnabled(false)
        CCCommonUtilsForLua:setButtonTitle(self.ui.m_plantBtn, getLang("106228")) -- 106228=前往
    else
        self.ui.m_giveBtn:setEnabled(true)
        self.ui.m_blessBtn:setEnabled(true)
        CCCommonUtilsForLua:setButtonTitle(self.ui.m_plantBtn, getLang("106228")) -- 106228=前往
    end
    if atoi(self.m_config.k4) - atoi(self.m_treeInfo.donateNum) <= 0 then
        self.ui.m_giveBtn:setEnabled(false)
    end
    if atoi(self.m_config.k14) - atoi(self.m_treeInfo.prayNum) <=0 then
        self.ui.m_blessBtn:setEnabled(false)
    end
    -- 进度条
    local maxNum = string.split(self.m_config.k1, "|")
    local scale = 0
    if self.m_status == 1 then
        scale = self.m_treeInfo.statusValue / maxNum[self.m_status]
        self.ui.m_progressLbl:setString(self.m_treeInfo.statusValue .. "/" .. maxNum[self.m_status])
    elseif self.m_status == 2 then
        scale = self.m_treeInfo.treePool / maxNum[self.m_status]
        self.ui.m_progressLbl:setString(self.m_treeInfo.treePool .. "/" .. maxNum[self.m_status])
    elseif self.m_status == 3 then
        self.ui.m_progressLbl:setString(getLang("4515007") .. ":" .. self.m_treeInfo.treePool)
        self.ui.m_progressLbl:setSystemFontSize(22)
        self.ui.m_nodeProgress:setVisible(false)
    end
    self.ui.m_progressBar:setScaleX(scale)
    -- Label
    if self.m_status >= 1 then
        self.ui.m_giveTime:setString(
            getLang("146333") .. atoi(self.m_config.k4) - atoi(self.m_treeInfo.donateNum)
        )
    else
        self.ui.m_giveTime:setString("")
    end
    if self.m_status == 3 then
        self.ui.m_blessTime:setString(
            getLang("146333") .. atoi(self.m_config.k14) - atoi(self.m_treeInfo.prayNum)
        )
    else
        self.ui.m_blessTime:setString("")
    end
    -- 花
    if atoi(self.m_treeInfo.treeEnergy) > 0 then
        self.ui.m_hua:setVisible(true)
    else
        self.ui.m_hua:setVisible(false)
    end
end

function SakuraTreeBlessNode:addSakuraTreeAni()
    self.ui.m_treeNode:removeAllChildren()
    if self.m_status > 0 then
        local tblSkeleton = {
            {
                parent = self.ui.m_treeNode,
                json = "SakuraTree_Sakura.json",
                atlas = "sk_SakuraTree_Sakura.atlas",
                animation = "diji"
            }
        }
        if self.m_status == 3 then
            tblSkeleton = {
                {
                    parent = self.ui.m_treeNode,
                    json = "SakuraTree_Sakura.json",
                    atlas = "sk_SakuraTree_Sakura.atlas",
                    animation = "gaoji_daiji"
                }
            }
        end
        for _, v in pairs(tblSkeleton) do
            local rootPath = CCFileUtils:sharedFileUtils():getWritablePath() .. "dresource/"
            local json = rootPath .. v.json
            local atlas = rootPath .. v.atlas
            if cc.FileUtils:getInstance():isFileExist(json) and cc.FileUtils:getInstance():isFileExist(atlas) then
                local animationObj = IFSkeletonAnimation:call("create", json, atlas)
                if animationObj then
                    animationObj:setTag(1)
                    animationObj:setToSetupPose()
                    animationObj:setAnimation(0, v.animation, true)
                    v.parent:addChild(animationObj)
                end
            end
        end
    end
end

function SakuraTreeBlessNode:onClickPlant()
    if self.m_status == -1 or self.m_status == 0 then
        local cross = GlobalData:call("getPlayerInfo"):getProperty("crossFightSrcServerId")
        if cross and cross == -1 then
            LuaWorldController:setPlaceData(
                {
                    type = 3
                }
            )
        else
            -- 跨服状态，无法查看或放置
            CCCommonUtilsForLua:call("flyHint", "", "", getLang("137705"))
        end
        local uid = GlobalData:call("shared"):getProperty("playerInfo"):getProperty("uid")
        local now = getTimeStamp()
    else
        PopupViewController:call("forceClearAll", true)
        WorldController:call("getInstance"):setProperty("openTargetIndex", atoi(self.m_treeInfo.pointId))
        local point = WorldController:call('getPointByIndex', atoi(self.m_treeInfo.pointId))
        local sceneid = SceneController:call("getCurrentSceneId")
        local scene = WorldMapView:call("instance")
        if sceneid == SCENE_ID_WORLD and scene ~= nil then
            scene:call("gotoTilePoint", point)
        else
            SceneController:call("gotoScene", SCENE_ID_WORLD, false, true, atoi(self.m_treeInfo.pointId))
        end
    end
end

function SakuraTreeBlessNode:onClickGive()
    PopupViewController:call("removeAllPopupView")
    local dict = CCDictionary:create()
    dict:setObject(CCString:create("FavoriteList"), "name")
    dict:setObject(CCString:create("3"), "openNum")
    LuaController:call("openPopViewInLua", dict)
    local uid = GlobalData:call("shared"):getProperty("playerInfo"):getProperty("uid")
    local now = getTimeStamp()
end

function SakuraTreeBlessNode:onClickBless()
    if self.m_config then
        local callBack = function(num)
            SakuraTreeController:sakuraBlessCmd(atoi(num))
        end
        require("game.CommonPopup.SelectLuaView")
        local view = SelectLuaView.create(self.m_config.k13, callBack, getLang("4515006"))
        PopupViewController:call("addPopupView", view)
    end
end

function SakuraTreeBlessNode:onClickTree()
    if self.m_status < 3 then
        return
    end
    self.m_clickTime = self.m_clickTime + 1
    if self.m_clickTime > atoi(self.m_treeInfo.luckcollect) then
        self.m_clickTime = 0
        SakuraTreeController:sakuraLuckCmd()
    end
    if self.ui.m_treeNode:getChildByTag(2) then
        self.ui.m_treeNode:getChildByTag(2):removeFromParent()
    end
    local rootPath = CCFileUtils:sharedFileUtils():getWritablePath() .. "dresource/"
    local json = rootPath .. "SakuraTree_Sakura.json"
    local atlas = rootPath .. "sk_SakuraTree_Sakura.atlas"
    if cc.FileUtils:getInstance():isFileExist(json) and cc.FileUtils:getInstance():isFileExist(atlas) then
        local animationObj = IFSkeletonAnimation:call("create", json, atlas)
        if animationObj then
            animationObj:setTag(2)
            animationObj:setToSetupPose()
            animationObj:setAnimation(0, "gaoji_dianji", false)
            animationObj:registerSpineEventHandler(
                function(event)
                    self:spineCompleteHandler(event)
                end,
                spEventType.SP_ANIMATION_COMPLETE
            )
            self.ui.m_treeNode:addChild(animationObj)
        end
    end
    self.ui.m_treeNode:getChildByTag(1):setVisible(false)
    local uid = GlobalData:call("shared"):getProperty("playerInfo"):getProperty("uid")
    local now = getTimeStamp()
end

function SakuraTreeBlessNode:spineCompleteHandler()
    self.ui.m_treeNode:getChildByTag(1):setVisible(true)
    self.ui.m_treeNode:getChildByTag(2):removeFromParent()
end

function SakuraTreeBlessNode:onClickHua()
    if self.ui.m_hua:isVisible() then
        self.ui.m_hua:setVisible(false)
        SakuraTreeController:sakuraCollectCmd()
    end
end

return SakuraTreeBlessNode
