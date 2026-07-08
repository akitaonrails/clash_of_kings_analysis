local CityStyleProcess = class("CityStyleProcess", PopupBaseView)

function CityStyleProcess:ctor(style)
    Drequire("game.civilization.CityStyle.CityStyleProcess_ui"):create(self, 1)
    self.style = style
end

function CityStyleProcess:start()
    self.resList = require("game.civilization.CityStyle.CityStyleMgr").getInstance():getPreloadTexture(self.style)
    -- self.resList = {}
    self.resCount = #self.resList
    self.resIdx = 1

    local loadResCallback
    loadResCallback = function()
        if self.resIdx > self.resCount then
            self:finish()
        else
            local textureName = self.resList[self.resIdx]
            cc.Director:getInstance():getTextureCache():addImage(textureName)

            self.resIdx = self.resIdx + 1
            self:refreshProgress()

            local dt = math.random(0, 0.27)
            local delay = cc.DelayTime:create(dt)
            local func = cc.CallFunc:create(loadResCallback)
            self:stopAllActions()
            self:runAction(cc.Sequence:create(delay, func))
        end
    end

    loadResCallback()
end

function CityStyleProcess:onEnter() self:start() end
function CityStyleProcess:onExit() end

function CityStyleProcess:refreshProgress()
    local percent  = self.resIdx / self.resCount
    percent = percent > 1 and 1 or percent
    self.ui.m_pro:setScaleX(percent)

    local x = self.ui.m_pro:getPositionX()
    local posX = x + percent * 352
    self.ui.m_particleNode:setPositionX(posX)

    if not self.initParticle then
        local particle = ParticleController:call("createParticleForLua", "particle/gloryProgress")
        self.ui.m_particleNode:addChild(particle)
        self.initParticle = true
    end
end

function CityStyleProcess:finish()
     local CityStyleMgr =  require("game.civilization.CityStyle.CityStyleMgr").getInstance()
    if CityStyleMgr.ishasSmallGame then 
    --    PopupViewController:call("forceClearAll", true)
       local LuaGuideController  =  require("game.guide.LuaGuideController").getInstance()
       LuaGuideController:runNewUserProcessOrder()
    else

        PopupViewController:call("forceClearAll", true)
        SceneController:call("gotoScene", SCENE_ID_MAIN)
        
        if  (CityStyleMgr.isViewCity and CityStyleMgr.isViewCity == "1") then 

            local LuaGuideController  =  require("game.guide.LuaGuideController").getInstance()
            LuaGuideController:runNewUserProcessOrder()

        end 
      
    end 
       
end

return CityStyleProcess