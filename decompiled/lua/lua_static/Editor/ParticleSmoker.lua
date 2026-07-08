--@author:MM
--@data:2017.03.13
--@desc:针对Particle的操作，按group来管理粒子。

--#pre
local Drequire = Drequire
local Dprint = Dprint
local EditorConfig = Drequire("Editor.EditorConfig")
local CustomUtility = Drequire("Editor.CustomUtility")
local type = type
local cc = cc

--#class
local ParticleSmoker = {}

--#function
--添加粒子到ui的粒子数据上。
--node:粒子节点本身。name:粒子的播放文件。status:当前粒子的状态，默认false，用来指示group之间的切换。
function ParticleSmoker:addParticle(uiSelf, nodeName, particleName, groupArray, isLoop)
    uiSelf.particleDict = uiSelf.particleDict or {}
    uiSelf.particleDict[nodeName] = {["node"]=uiSelf[nodeName], ["name"]=particleName, ["group"]=groupArray, ["loop"]=isLoop, ["status"]=false}
end

--启动某组粒子。groupId=nil或者""是启动默认打开的那些粒子，一般在进入功能界面时候就会启动。
function ParticleSmoker:startGroup(uiSelf, groupId)
    if not uiSelf.particleDict then
        return
    end
    groupId = nil == groupId and "" or groupId
    for k, v in pairs(uiSelf.particleDict) do
        for p , gid in pairs(v["group"]) do
            if gid == "" and v["status"] then --忽略默认态
                break
            end
            if gid == groupId then --指定group的操作
                v["node"]:setVisible(true)
                if v["status"] then
                    if v["loop"] then --loop型不管。
                        --
                    else --nonloop型再启动。
                        self:emitParticle(v)
                    end
                else
                    v["status"] = true
                    self:emitParticle(v)
                end
                break
            else --其他group的操作
                v["node"]:setVisible(false)
            end
        end
    end
end

--启动某个粒子。
function ParticleSmoker:emitParticle(ptData)
    -- Dprint("node/name/group/loop", ptData["node"], ptData["name"], ptData["group"], ptData["loop"])
    CustomUtility:CreateParticle(ptData)
end

return ParticleSmoker
