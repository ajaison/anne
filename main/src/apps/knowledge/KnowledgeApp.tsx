import { useState, useEffect } from 'react';
import { Link, useNavigate } from 'react-router-dom';
import { ArrowRight, Plus, Folder, Timer, Telescope, Route, Search, Loader, Trash2 } from 'lucide-react';
import { fetchProjects, createProject, deleteProject } from './services/supabase';
import type { Project } from './types';
import { pathwayForProject } from './curricula/pathways';
import './KnowledgeApp.css';

const KnowledgeApp = () => {
    const navigate = useNavigate();
    const [projects, setProjects] = useState<Project[]>([]);
    const [loading, setLoading] = useState(true);
    const [isCreating, setIsCreating] = useState(false);
    const [newProjectName, setNewProjectName] = useState('');
    const [newProjectDesc, setNewProjectDesc] = useState('');
    const [searchQuery, setSearchQuery] = useState('');

    useEffect(() => {
        loadProjects();
    }, []);

    const loadProjects = async () => {
        try {
            setLoading(true);
            const { data, error } = await fetchProjects();
            if (error) {
                console.error('Supabase Error:', error);
                // We'll still keep going so the screen doesn't crash
            } else {
                setProjects(data || []);
            }
        } catch (err) {
            console.error('Fatal Connection Error:', err);
        } finally {
            setLoading(false);
        }
    };

    const handleCreateProject = async (e: React.FormEvent) => {
        e.preventDefault();
        if (!newProjectName.trim()) return;

        const { error } = await createProject(newProjectName, newProjectDesc);
        if (error) {
            alert('Failed to create project: ' + error.message);
        } else {
            setNewProjectName('');
            setNewProjectDesc('');
            setIsCreating(false);
            loadProjects();
        }
    };

    const handleDeleteProject = async (e: React.MouseEvent, id: string) => {
        e.stopPropagation();
        if (!confirm('Are you sure you want to delete this project and all its decks?')) return;
        
        const { error } = await deleteProject(id);
        if (error) {
            alert('Failed to delete project: ' + error.message);
        } else {
            loadProjects();
        }
    };

    const filteredProjects = projects.filter(p => 
        p.name.toLowerCase().includes(searchQuery.toLowerCase())
    );

    const showJava = !projects.some(project => pathwayForProject(project.name)?.id === 'java-core') &&
        'java 27 pathway'.includes(searchQuery.trim().toLowerCase());

    return (
        <div className="knowledge-container library-home">
            <header className="knowledge-header">
                <h1>Knowledge hub</h1>
                <div className="practice-options">
                    <Link to="/knowledge/review?duration=15">
                        <span><Timer size={18}/>15 min</span>
                        <strong>Mixed review <ArrowRight/></strong>
                        <small>Revisit questions across your projects.</small>
                        <svg className="review-art" viewBox="0 0 172 144" fill="none" aria-hidden="true">
                          <g transform="rotate(-19 88 100)">
                            <rect x="20" y="23" width="90" height="117" rx="12" fill="#80af94"/>
                          </g>
                          <rect x="44" y="17" width="90" height="117" rx="12" fill="#c0dfad"/>
                          <g transform="rotate(14 101 79)">
                            <rect x="59" y="17" width="90" height="117" rx="12" fill="#f6f6e9"/>
                            <circle cx="104" cy="59" r="22" fill="#d4e9c9"/>
                            <path d="m94 59 7 7 14-15M80 96h48m-48 11h31" stroke="#33624d" strokeWidth="4" strokeLinecap="round" strokeLinejoin="round"/>
                          </g>
                        </svg>
                    </Link>
                    <Link to="/knowledge/prelearn">
                        <span><Telescope size={18}/>10 min</span>
                        <strong>Topic preview <ArrowRight/></strong>
                        <small>Try a topic without changing your schedule.</small>
                    </Link>
                </div>
                <div className="library-toolbar">
                    <h2>Projects</h2>
                    <div className="search-bar">
                        <Search size={18} className="search-icon" />
                        <input 
                            type="text" 
                            placeholder="Search projects" aria-label="Search projects"
                            value={searchQuery}
                            onChange={(e) => setSearchQuery(e.target.value)}
                        />
                    </div>
                    <button className="add-project-btn" onClick={() => setIsCreating(true)}>
                        <Plus size={20} /> New project
                    </button>
                </div>
            </header>
            
            <main className="knowledge-content">
                {isCreating && (
                    <div className="project-form-card">
                        <h2>Create New Project</h2>
                        <form onSubmit={handleCreateProject}>
                            <input 
                                type="text" 
                                placeholder="Project Name (e.g., Technology)" 
                                value={newProjectName}
                                onChange={(e) => setNewProjectName(e.target.value)}
                                autoFocus
                            />
                            <textarea 
                                placeholder="Description (Optional)"
                                value={newProjectDesc}
                                onChange={(e) => setNewProjectDesc(e.target.value)}
                            />
                            <div className="form-actions">
                                <button type="button" className="cancel-btn" onClick={() => setIsCreating(false)}>Cancel</button>
                                <button type="submit" className="submit-btn" disabled={!newProjectName.trim()}>Create Project</button>
                            </div>
                        </form>
                    </div>
                )}

                {loading ? (
                    <div className="loading-state">
                        <Loader size={40} className="animate-spin" />
                        <p>Loading your vault...</p>
                    </div>
                ) : filteredProjects.length > 0 || showJava ? (
                    <div className="project-grid">
                        {showJava && <button className="project-card" onClick={() => navigate('/knowledge/java')}>
                            <Folder className="project-icon" size={24} />
                            <span className="project-info"><strong>Java 27 pathway</strong></span>
                            <span className="deck-tag">Explore lessons</span>
                        </button>}
                        {filteredProjects.map(project => {
                            const pathway = pathwayForProject(project.name);
                            return <article key={project.id} className="project-card">
                                {pathway ? <Route className="project-icon"/> : <Folder className="project-icon"/>}
                                <div className="project-info">
                                    <h3><Link to={`/knowledge/project/${project.id}${pathway ? '/pathway/' + pathway.id : ''}`}>{project.name}<ArrowRight size={19}/></Link></h3>
                                    {project.description && <p>{project.description}</p>}
                                </div>
                                <div className="card-footer">
                                    {pathway && <span className="deck-tag">Learning pathway</span>}
                                    <span className="date-badge">Created {new Date(project.created_at).toLocaleDateString()}</span>
                                    <button 
                                        className="delete-card-btn" 
                                        onClick={(e) => handleDeleteProject(e, project.id)}
                                        title="Delete Project" aria-label={`Delete ${project.name}`}
                                    >
                                        <Trash2 size={16} />
                                    </button>
                                </div>
                            </article>;
                        })}
                    </div>
                ) : (
                    <div className="empty-state">
                        <Folder size={60} className="empty-icon" />
                        <h2>No projects found.</h2>
                        <p>Create your first project to start organizing your knowledge.</p>
                        {!isCreating && (
                            <button className="primary-btn" onClick={() => setIsCreating(true)}>
                                Create Project
                            </button>
                        )}
                    </div>
                )}
            </main>
        </div>
    );
};

export default KnowledgeApp;
