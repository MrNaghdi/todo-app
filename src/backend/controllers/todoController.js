const { getTodosByUser, createTodo, updateTodoStatus, deleteTodo } = require('../models/todoModel');

const getTodos = async (req, res) => {
    try {
        const todos = await getTodosByUser(req.user.id);
        res.json(todos);
    } catch (err) {
        res.status(500).json({ error: err.message });
    }
};

const addTodo = async (req, res) => {
    const { task } = req.body;
    if (!task) return res.status(400).json({ error: 'Task is required' });

    try {
        const newTodo = await createTodo(req.user.id, task);
        res.status(201).json(newTodo);
    } catch (err) {
        res.status(500).json({ error: err.message });
    }
};

const toggleComplete = async (req, res) => {
    const { id } = req.params;
    const { completed } = req.body;

    if (typeof completed !== 'boolean') {
        return res.status(400).json({ error: 'completed must be a boolean' });
    }

    try {
        const updatedTodo = await updateTodoStatus(id, req.user.id, completed);
        if (!updatedTodo) return res.status(404).json({ error: 'Todo not found' });
        res.json(updatedTodo);
    } catch (err) {
        res.status(500).json({ error: err.message });
    }
};

const removeTodo = async (req, res) => {
    const { id } = req.params;

    try {
        await deleteTodo(id, req.user.id);
        res.status(204).send(); // No content
    } catch (err) {
        res.status(500).json({ error: err.message });
    }
};

module.exports = { getTodos, addTodo, toggleComplete, removeTodo };